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
  
  Define *lpszData = AllocateMemory(8)
  Define *lpszDecoded = AllocateMemory(8)
  
  PokeS(*lpszData, "TestData", 8, #PB_Ascii)
  
  Define lpszEncoded.s = ZmqSecurity::Z85EncodeStr(*lpszData, 8)
  PrintN("Z85 Encode: " + lpszEncoded)
  
  If ZmqSecurity::Z85DecodeStr(lpszEncoded, *lpszDecoded, 8)
    PrintN("Z85 Decode: " + PeekS(*lpszDecoded, 8, #PB_Ascii))
  Else
    PrintN("Z85 Decode failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  EndIf
  
  FreeMemory(*lpszDecoded)
  FreeMemory(*lpszData)
  
  Input()
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModuleZ85.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
