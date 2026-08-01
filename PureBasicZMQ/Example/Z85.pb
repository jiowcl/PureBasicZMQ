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
  
  Define *lpszData = AllocateMemory(8)
  Define *lpszDecoded = AllocateMemory(8)
  
  PokeS(*lpszData, "TestData", 8, #PB_Ascii)
  
  Define lpszEncoded.s = ZmqZ85EncodeStr(hLibrary, *lpszData, 8)
  PrintN("Z85 Encode: " + lpszEncoded)
  
  If ZmqZ85DecodeStr(hLibrary, lpszEncoded, *lpszDecoded, 8)
    PrintN("Z85 Decode: " + PeekS(*lpszDecoded, 8, #PB_Ascii))
  Else
    PrintN("Z85 Decode failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  EndIf
  
  FreeMemory(*lpszDecoded)
  FreeMemory(*lpszData)
  
  Input()
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 11
; Folding = -
; EnableXP
; Executable = ..\Z85.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
