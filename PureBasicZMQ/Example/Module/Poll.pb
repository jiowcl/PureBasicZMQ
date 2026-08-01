;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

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

Global lpszServerAddr.s = "tcp://*:1712"

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  Define Socket.i = ZmqSocket::Socket(Context, #ZMQ_PULL)
  Define Rc.i = ZmqSocket::Bind(Socket, lpszServerAddr)
  
  ZmqSocket::SetsockoptInt(Socket, #ZMQ_LINGER, 0)
  
  PrintN("Bind an IP address: " + lpszServerAddr)
  PrintN("Polling for 5 timeouts (500 ms each)...")
  
  Dim items.ZmqPollItemT(0)
  Define i.i
  
  For i = 1 To 5
    items(0)\socket = Socket
    items(0)\fd = 0
    items(0)\events = #ZMQ_POLLIN
    items(0)\revents = 0
    
    Rc = ZmqPoll::Poll(@items(0), 1, 500)
    
    If Rc > 0 And (items(0)\revents & #ZMQ_POLLIN)
      Define *lpszBuffer = AllocateMemory(64)
      
      ZmqSocket::Recv(Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
      PrintN("Received: " + PeekS(*lpszBuffer, -1, #PB_UTF8))
      
      FreeMemory(*lpszBuffer)
    ElseIf Rc = 0
      PrintN("Poll timeout #" + Str(i))
    Else
      PrintN("Poll error: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    EndIf
  Next
  
  ZmqSocket::Close(Socket)
  ZmqContext::Shutdown(Context)
  
  Input()
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModulePoll.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
