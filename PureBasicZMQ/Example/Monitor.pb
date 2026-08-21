;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; Socket monitor demo: REP/REQ with inproc monitor events (ACCEPTED / CLOSED).

EnableExplicit

IncludeFile "../Core/ZeroMQ.pbi"

Global lpszCurrentDir.s = GetCurrentDirectory()

; Libzmq version (x86/x64)
CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
  Global lpszLibZmqDir.s = "Library/x64"
  Global lpszLibZmqDll.s = lpszCurrentDir + lpszLibZmqDir + "/libzmq.dll"
  
  SetCurrentDirectory(lpszCurrentDir + lpszLibZmqDir)
CompilerElse
  Global lpszLibZmqDir.s = "Library/x86"
  Global lpszLibZmqDll.s = lpszCurrentDir + lpszLibZmqDir + "/libzmq.dll"
  
  SetCurrentDirectory(lpszCurrentDir + lpszLibZmqDir)
CompilerEndIf

Global lpszServerAddr.s = "tcp://*:1700"
Global lpszServerClientAddr.s = "tcp://localhost:1700"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

; Rep Server
ProcedureC TestZmqThreadRepProc(vData.i)
  Protected.i Socket = vData
  
  PrintN("REP thread ready: " + lpszServerAddr)
  
  While 1
    Define *lpszBuffer = AllocateMemory(256)
    Define lpszMessage.s = "Hi"
    Define MessageBytes.i = ZmqRecv(hLibrary, Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
    
    If MessageBytes = -1
      If ZmqErrno(hLibrary) = #ETERM
        FreeMemory(*lpszBuffer)
        Break
      EndIf
      
      PrintN("REP recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
    Else
      PrintN("Received: " + PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
      
      If ZmqSend(hLibrary, Socket, lpszMessage, Len(lpszMessage), 0) = -1
        PrintN("REP send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      EndIf
    EndIf
    
    FreeMemory(*lpszBuffer)
  Wend
EndProcedure

; Rep Server Monitor
ProcedureC TestZmqThreadRepMonitorProc(vData.i)
  Protected.i Socket = vData
  
  PrintN("Monitor thread ready")
  
  While 1
    Define vMsgRecv1.ZmqMsgT
    Define vMsgRecv2.ZmqMsgT
    Define vRecv.i
    
    ZmqMsgInit(hLibrary, vMsgRecv1)
    ZmqMsgInit(hLibrary, vMsgRecv2)
    
    vRecv = ZmqMsgRecv(hLibrary, vMsgRecv1, Socket, 0)
    
    If vRecv = -1
      ZmqMsgClose(hLibrary, vMsgRecv1)
      ZmqMsgClose(hLibrary, vMsgRecv2)
      
      If ZmqErrno(hLibrary) = #ETERM
        Break
      EndIf
      
      Continue
    EndIf
    
    vRecv = ZmqMsgRecv(hLibrary, vMsgRecv2, Socket, 0)
    
    If vRecv = -1
      ZmqMsgClose(hLibrary, vMsgRecv1)
      ZmqMsgClose(hLibrary, vMsgRecv2)
      
      If ZmqErrno(hLibrary) = #ETERM
        Break
      EndIf
      
      Continue
    EndIf
    
    Define eventId.u = PeekU(ZmqMsgData(hLibrary, vMsgRecv1))
    Define eventValue.l = PeekL(ZmqMsgData(hLibrary, vMsgRecv1) + 2)
    Define address.s = PeekS(ZmqMsgData(hLibrary, vMsgRecv2), ZmqMsgSize(hLibrary, vMsgRecv2), #PB_UTF8)
    
    Select eventId
      Case #ZMQ_EVENT_ACCEPTED
        PrintN("Event #ZMQ_EVENT_ACCEPTED value=" + Str(eventValue) + " addr=" + address)
      Case #ZMQ_EVENT_CLOSED
        PrintN("Event #ZMQ_EVENT_CLOSED value=" + Str(eventValue) + " addr=" + address)
    EndSelect
    
    ZmqMsgClose(hLibrary, vMsgRecv1)
    ZmqMsgClose(hLibrary, vMsgRecv2)
  Wend
EndProcedure

; Req Client
ProcedureC TestZmqThreadReqProc(vData.i)
  Protected.i Socket = vData
  Protected.i i
  
  PrintN("REQ thread ready: " + lpszServerClientAddr)
  Delay(200)
  
  For i = 0 To 20
    Define *lpszBuffer = AllocateMemory(256)
    Define lpszMessage.s = "From Client"
    Define MessageBytes.i
    
    If ZmqSend(hLibrary, Socket, lpszMessage, Len(lpszMessage), 0) = -1
      PrintN("REQ send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
    Else
      MessageBytes = ZmqRecv(hLibrary, Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
      
      If MessageBytes = -1
        PrintN("REQ recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        PrintN("Reply From Server: " + PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
      EndIf
    EndIf
    
    FreeMemory(*lpszBuffer)
    Delay(100)
  Next
EndProcedure

If hLibrary
  OpenConsole()
  
  Define ContextRep.i = ZmqCtxNew(hLibrary)
  Define SocketRep.i = ZmqSocket(hLibrary, ContextRep, #ZMQ_REP)
  
  If ZmqSocketMonitor(hLibrary, SocketRep, "inproc://monitor.rep", #ZMQ_EVENT_ACCEPTED + #ZMQ_EVENT_CLOSED) <> 0
    PrintN("SocketMonitor failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  EndIf
  
  Define RcRep.i = ZmqBind(hLibrary, SocketRep, lpszServerAddr)
  
  If RcRep <> 0
    PrintN("REP bind failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    Define SocketMonitor.i = ZmqSocket(hLibrary, ContextRep, #ZMQ_PAIR)
    Define RcMonitor.i = ZmqConnect(hLibrary, SocketMonitor, "inproc://monitor.rep")
    
    If RcMonitor <> 0
      PrintN("Monitor connect failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
    Else
      Define ContextReq.i = ZmqCtxNew(hLibrary)
      Define SocketReq.i = ZmqSocket(hLibrary, ContextReq, #ZMQ_REQ)
      Define RcReq.i = ZmqConnect(hLibrary, SocketReq, lpszServerClientAddr)
      
      If RcReq <> 0
        PrintN("REQ connect failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        Define threadMonitor.i = ZmqThreadstart(hLibrary, @TestZmqThreadRepMonitorProc(), SocketMonitor)
        Define threadRep.i = ZmqThreadstart(hLibrary, @TestZmqThreadRepProc(), SocketRep)
        Define threadReq.i = ZmqThreadstart(hLibrary, @TestZmqThreadReqProc(), SocketReq)
        
        PrintN("Monitor demo running. Press Enter to stop.")
        Input()
        
        ZmqThreadclose(hLibrary, threadMonitor)
        ZmqThreadclose(hLibrary, threadRep)
        ZmqThreadclose(hLibrary, threadReq)
      EndIf
      
      ZmqClose(hLibrary, SocketReq)
      ZmqCtxShutdown(hLibrary, ContextReq)
    EndIf
    
    ZmqClose(hLibrary, SocketMonitor)
  EndIf
  
  ZmqClose(hLibrary, SocketRep)
  ZmqCtxShutdown(hLibrary, ContextRep)
  
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 6.12 LTS (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\Monitor.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
