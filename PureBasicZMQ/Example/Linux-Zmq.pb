;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

EnableExplicit

IncludeFile "../Core/ZeroMQ.pbi"

Global lpszCurrentDir.s = GetCurrentDirectory()

; Libzmq version (x86/x64)
CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
  Global lpszLibZmqDir.s = "/usr/lib/x86_64-linux-gnu"
  Global lpszLibZmqDll.s = lpszLibZmqDir + "/libzmq.so"
  
  SetCurrentDirectory(lpszCurrentDir)
CompilerElse
  Global lpszLibZmqDir.s = "/usr/lib/x86_64-linux-gnu"
  Global lpszLibZmqDll.s = lpszLibZmqDir + "/libzmq.so"  
  
  SetCurrentDirectory(lpszCurrentDir)
CompilerEndIf

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define major.i = 0
  Define minor.i = 0
  Define patch.i = 0

  ZmqVersion(hLibrary, @major, @minor, @patch)

  PrintN("Zmq Version: " + major + minor + patch)
  
  Input()
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x86)
; ExecutableFormat = Console
; CursorPosition = 37
; Folding = -
; EnableXP
; Executable = ..\Zmq.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com