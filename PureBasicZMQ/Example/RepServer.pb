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

Global lpszServerAddr.s = "tcp://*:1700"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_REP)
  Define Rc.i = ZmqBind(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Bind failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("Bind an IP address: " + lpszServerAddr)
    
    Define lTotal.l = 0
    
    While 1
      lTotal = lTotal + 1
      
      Define *lpszBuffer = AllocateMemory(256)
      Define lpszMessage.s = "Hi " + Str(lTotal)
      Define MessageBytes.i = ZmqRecv(hLibrary, Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
      
      If MessageBytes = -1
        PrintN("Recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        PrintN("Received: " + PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
        
        If ZmqSend(hLibrary, Socket, lpszMessage, Len(lpszMessage), 0) = -1
          PrintN("Send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        EndIf
      EndIf
      
      FreeMemory(*lpszBuffer)
    Wend
  EndIf
  
  ZmqClose(hLibrary, Socket)
  ZmqCtxShutdown(hLibrary, Context)
  
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 33
; FirstLine = 14
; Folding = -
; EnableXP
; Executable = ..\RepServer.exe
; CurrentDirectory = ..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
