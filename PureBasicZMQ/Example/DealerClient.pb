;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; DEALER / ROUTER: async client. DEALER sends/receives without REQ strict send-recv alternation.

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

Global lpszServerAddr.s = "tcp://localhost:1702"
Global lpszRoutingId.s = "dealer-1"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_DEALER)
  
  If ZmqSetsockopt(hLibrary, Socket, #ZMQ_ROUTING_ID, lpszRoutingId, Len(lpszRoutingId)) <> 0
    PrintN("Setsockopt ROUTING_ID failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  EndIf
  
  Define Rc.i = ZmqConnect(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Connect failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("DEALER connect: " + lpszServerAddr + " (id=" + lpszRoutingId + ")")
    Delay(200)
    
    Define i.i
    
    For i = 1 To 10
      Define lpszMessage.s = "Hello #" + Str(i)
      Define *lpszBuffer = AllocateMemory(256)
      Define MessageBytes.i
      
      If ZmqSend(hLibrary, Socket, lpszMessage, Len(lpszMessage), 0) = -1
        PrintN("Send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        MessageBytes = ZmqRecv(hLibrary, Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
        
        If MessageBytes = -1
          PrintN("Recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        Else
          PrintN("Reply: " + PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
        EndIf
      EndIf
      
      FreeMemory(*lpszBuffer)
      Delay(50)
    Next
  EndIf
  
  ZmqClose(hLibrary, Socket)
  ZmqCtxShutdown(hLibrary, Context)
  
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\DealerClient.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
