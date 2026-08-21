;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; PAIR: exclusive 1:1 socket (connect side).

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

Global lpszServerAddr.s = "tcp://localhost:1703"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_PAIR)
  Define Rc.i = ZmqConnect(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Connect failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("PAIR connect: " + lpszServerAddr)
    Delay(200)
    
    Define i.i
    
    For i = 1 To 10
      Define lpszMessage.s = "Ping #" + Str(i)
      Define *lpszBuffer = AllocateMemory(256)
      Define MessageBytes.i
      
      If ZmqSend(hLibrary, Socket, lpszMessage, Len(lpszMessage), 0) = -1
        PrintN("Send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        MessageBytes = ZmqRecv(hLibrary, Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
        
        If MessageBytes = -1
          PrintN("Recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        Else
          PrintN(PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
        EndIf
      EndIf
      
      FreeMemory(*lpszBuffer)
      Delay(50)
    Next
  EndIf
  
  ZmqClose(hLibrary, Socket)
  ZmqCtxShutdown(hLibrary, Context)
  
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\PairClient.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
