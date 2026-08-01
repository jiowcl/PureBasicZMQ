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
  
  If ZmqRuntime::Has("curve") = 0
    PrintN("libzmq was built without CURVE support (zmq_has(" + Chr(34) + "curve" + Chr(34) + ") = 0).")
  Else
    Define *lpszPublic = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    Define *lpszSecret = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    
    If ZmqSecurity::CurveKeypair(*lpszPublic, *lpszSecret) = 0
      Define lpszPublic.s = PeekS(*lpszPublic, -1, #PB_Ascii)
      Define lpszSecret.s = PeekS(*lpszSecret, -1, #PB_Ascii)
      Define lpszDerived.s = ZmqSecurity::CurvePublicStr(lpszSecret)
      
      PrintN("Public Key : " + lpszPublic)
      PrintN("Secret Key : " + lpszSecret)
      PrintN("Derived Pub: " + lpszDerived)
      
      If lpszPublic = lpszDerived
        PrintN("CurvePublic matches CurveKeypair public key.")
      EndIf
    Else
      PrintN("CurveKeypair failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    EndIf
    
    FreeMemory(*lpszSecret)
    FreeMemory(*lpszPublic)
  EndIf
  
  Input()
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModuleCurveKeypair.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
