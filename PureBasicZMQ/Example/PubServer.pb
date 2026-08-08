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

Global lpszServerAddr.s = "tcp://*:1689"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_PUB)
  Define Rc.i = ZmqBind(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Bind failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("Bind an IP address: " + lpszServerAddr)
    
    ; Allow subscribers time to connect (slow joiner).
    Delay(200)
    
    While 1
      Define lpszTopic.s = "quotes"
      Define lpszMessage.s = "Bid:" + Random(9000, 1000) + ",Ask:" + Random(9000, 1000)
      
      If ZmqSend(hLibrary, Socket, lpszTopic, Len(lpszTopic), #ZMQ_SNDMORE) = -1
        PrintN("Send topic failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      ElseIf ZmqSend(hLibrary, Socket, lpszMessage, Len(lpszMessage), 0) = -1
        PrintN("Send message failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        PrintN("Published: " + lpszMessage)
      EndIf
      
      Delay(100)
    Wend
  EndIf
  
  ZmqClose(hLibrary, Socket)
  ZmqCtxShutdown(hLibrary, Context)
  
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 11
; Folding = -
; EnableXP
; Executable = ..\PubServer.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
