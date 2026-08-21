;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; PUSH / PULL pipeline: ventilator (PUSH bind) sends work units to workers.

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

Global lpszServerAddr.s = "tcp://*:1701"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_PUSH)
  Define Rc.i = ZmqBind(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Bind failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("PUSH bind: " + lpszServerAddr)
    Delay(200)
    
    Define TaskId.i = 0
    
    While 1
      TaskId = TaskId + 1
      
      Define lpszMessage.s = "Task #" + Str(TaskId)
      
      If ZmqSend(hLibrary, Socket, lpszMessage, Len(lpszMessage), 0) = -1
        PrintN("Send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        PrintN("Pushed: " + lpszMessage)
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
; EnableXP
; Executable = ..\PushServer.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
