;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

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

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define major.i = 0
  Define minor.i = 0
  Define patch.i = 0
  
  ZmqVersion(hLibrary, @major, @minor, @patch)
  PrintN("Zmq Version: " + Str(major) + "." + Str(minor) + "." + Str(patch))
  
  PrintN("Has ipc: " + Str(ZmqHas(hLibrary, "ipc")))
  PrintN("Has curve: " + Str(ZmqHas(hLibrary, "curve")))
  PrintN("Has draft: " + Str(ZmqHas(hLibrary, "draft")))
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_REP)
  Define SocketType.l = 0
  
  ZmqSetsockoptInt(hLibrary, Socket, #ZMQ_LINGER, 0)
  
  Define Rc.i = ZmqGetsockoptInt(hLibrary, Socket, #ZMQ_TYPE, @SocketType)
  
  If Rc <> 0
    PrintN("Getsockopt failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("Socket Type: " + Str(SocketType))
  EndIf
  
  If ZmqClose(hLibrary, Socket) <> 0
    PrintN("Close failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  EndIf
  
  ZmqCtxShutdown(hLibrary, Context)
  
  Input()
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 11
; Folding = -
; EnableXP
; Executable = ..\Has.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
