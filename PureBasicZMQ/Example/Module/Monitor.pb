;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; Socket monitor demo: REP/REQ with inproc monitor events (ACCEPTED / CLOSED).

EnableExplicit

IncludeFile "../../Core/Enums.pbi"
IncludeFile "../../Core/ZeroMQWrapper.pbi"

UseModule ZeroMQWrapper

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

; Rep Server
ProcedureC TestZmqThreadRepProc(vData.i)
  Protected.i Socket = vData
  
  PrintN("REP thread ready: " + lpszServerAddr)
  
  While 1
    Define *lpszBuffer = AllocateMemory(256)
    Define lpszMessage.s = "Hi"
    Define MessageBytes.i = ZmqSocket::Recv(Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
    
    If MessageBytes = -1
      If ZmqRuntime::Errno() = #ETERM
        FreeMemory(*lpszBuffer)
        Break
      EndIf
      
      PrintN("REP recv failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    Else
      PrintN("Received: " + PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
      
      If ZmqSocket::Send(Socket, lpszMessage, Len(lpszMessage), 0) = -1
        PrintN("REP send failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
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
    
    ZmqMsg::Init(vMsgRecv1)
    ZmqMsg::Init(vMsgRecv2)
    
    vRecv = ZmqMsg::Recv(vMsgRecv1, Socket, 0)
    
    If vRecv = -1
      ZmqMsg::Close(vMsgRecv1)
      ZmqMsg::Close(vMsgRecv2)
      
      If ZmqRuntime::Errno() = #ETERM
        Break
      EndIf
      
      Continue
    EndIf
    
    vRecv = ZmqMsg::Recv(vMsgRecv2, Socket, 0)
    
    If vRecv = -1
      ZmqMsg::Close(vMsgRecv1)
      ZmqMsg::Close(vMsgRecv2)
      
      If ZmqRuntime::Errno() = #ETERM
        Break
      EndIf
      
      Continue
    EndIf
    
    Define eventId.u = PeekU(ZmqMsg::ZData(vMsgRecv1))
    Define eventValue.l = PeekL(ZmqMsg::ZData(vMsgRecv1) + 2)
    Define address.s = PeekS(ZmqMsg::ZData(vMsgRecv2), ZmqMsg::Size(vMsgRecv2), #PB_UTF8)
    
    Select eventId
      Case #ZMQ_EVENT_ACCEPTED
        PrintN("Event #ZMQ_EVENT_ACCEPTED value=" + Str(eventValue) + " addr=" + address)
      Case #ZMQ_EVENT_CLOSED
        PrintN("Event #ZMQ_EVENT_CLOSED value=" + Str(eventValue) + " addr=" + address)
    EndSelect
    
    ZmqMsg::Close(vMsgRecv1)
    ZmqMsg::Close(vMsgRecv2)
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
    
    If ZmqSocket::Send(Socket, lpszMessage, Len(lpszMessage), 0) = -1
      PrintN("REQ send failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    Else
      MessageBytes = ZmqSocket::Recv(Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
      
      If MessageBytes = -1
        PrintN("REQ recv failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      Else
        PrintN("Reply From Server: " + PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
      EndIf
    EndIf
    
    FreeMemory(*lpszBuffer)
    Delay(100)
  Next
EndProcedure

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define ContextRep.i = ZmqContext::New()
  Define SocketRep.i = ZmqSocket::Socket(ContextRep, #ZMQ_REP)
  
  If ZmqSocket::SocketMonitor(SocketRep, "inproc://monitor.rep", #ZMQ_EVENT_ACCEPTED + #ZMQ_EVENT_CLOSED) <> 0
    PrintN("SocketMonitor failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  EndIf
  
  Define RcRep.i = ZmqSocket::Bind(SocketRep, lpszServerAddr)
  
  If RcRep <> 0
    PrintN("REP bind failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  Else
    Define SocketMonitor.i = ZmqSocket::Socket(ContextRep, #ZMQ_PAIR)
    Define RcMonitor.i = ZmqSocket::Connect(SocketMonitor, "inproc://monitor.rep")
    
    If RcMonitor <> 0
      PrintN("Monitor connect failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    Else
      Define ContextReq.i = ZmqContext::New()
      Define SocketReq.i = ZmqSocket::Socket(ContextReq, #ZMQ_REQ)
      Define RcReq.i = ZmqSocket::Connect(SocketReq, lpszServerClientAddr)
      
      If RcReq <> 0
        PrintN("REQ connect failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      Else
        Define threadMonitor.i = ZmqHelper::Threadstart(@TestZmqThreadRepMonitorProc(), SocketMonitor)
        Define threadRep.i = ZmqHelper::Threadstart(@TestZmqThreadRepProc(), SocketRep)
        Define threadReq.i = ZmqHelper::Threadstart(@TestZmqThreadReqProc(), SocketReq)
        
        PrintN("Monitor demo running. Press Enter to stop.")
        Input()
        
        ZmqHelper::Threadclose(threadMonitor)
        ZmqHelper::Threadclose(threadRep)
        ZmqHelper::Threadclose(threadReq)
      EndIf
      
      ZmqSocket::Close(SocketReq)
      ZmqContext::Shutdown(ContextReq)
    EndIf
    
    ZmqSocket::Close(SocketMonitor)
  EndIf
  
  ZmqSocket::Close(SocketRep)
  ZmqContext::Shutdown(ContextRep)
  
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 130
; FirstLine = 96
; Folding = -
; EnableXP
; Executable = ..\..\ModuleMonitor.exe
; CurrentDirectory = ../../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
