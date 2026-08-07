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

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define major.i = 0
  Define minor.i = 0
  Define patch.i = 0
  
  ZmqRuntime::Version(@major, @minor, @patch)
  PrintN("Zmq Version: " + Str(major) + "." + Str(minor) + "." + Str(patch))
  
  PrintN("Has ipc: " + Str(ZmqRuntime::Has("ipc")))
  PrintN("Has curve: " + Str(ZmqRuntime::Has("curve")))
  PrintN("Has draft: " + Str(ZmqRuntime::Has("draft")))
  
  Define Context.i = ZmqContext::New()
  Define Socket.i = ZmqSocket::Socket(Context, #ZMQ_REP)
  Define SocketType.l = 0
  
  ZmqSocket::SetsockoptInt(Socket, #ZMQ_LINGER, 0)
  
  Define Rc.i = ZmqSocket::GetsockoptInt(Socket, #ZMQ_TYPE, @SocketType)
  
  If Rc <> 0
    PrintN("Getsockopt failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  Else
    PrintN("Socket Type: " + Str(SocketType))
  EndIf
  
  If ZmqSocket::Close(Socket) <> 0
    PrintN("Close failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  EndIf
  
  ZmqContext::Shutdown(Context)
  
  Input()
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModuleHas.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
