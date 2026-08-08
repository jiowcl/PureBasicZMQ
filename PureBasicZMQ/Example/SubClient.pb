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

Global lpszServerAddr.s = "tcp://localhost:1689"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_SUB)
  Define lpszSubscribe.s = "quotes"
  
  ; Subscribe before connect to reduce missed early messages.
  ZmqSetsockopt(hLibrary, Socket, #ZMQ_SUBSCRIBE, lpszSubscribe, Len(lpszSubscribe))
  
  Define Rc.i = ZmqConnect(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Connect failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("Connected: " + lpszServerAddr + " (subscribe=" + lpszSubscribe + ")")
    
    While 1
      Define *lpszTopicBuffer = AllocateMemory(256)
      Define *lpszBuffer = AllocateMemory(256)
      Define TopicBytes.i
      Define MessageBytes.i
      
      TopicBytes = ZmqRecv(hLibrary, Socket, *lpszTopicBuffer, MemorySize(*lpszTopicBuffer), 0)
      
      If TopicBytes = -1
        PrintN("Recv topic failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        MessageBytes = ZmqRecv(hLibrary, Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
        
        If MessageBytes = -1
          PrintN("Recv message failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        Else
          PrintN(PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
        EndIf
      EndIf
      
      FreeMemory(*lpszTopicBuffer)
      FreeMemory(*lpszBuffer)
    Wend
  EndIf
  
  ZmqClose(hLibrary, Socket)
  ZmqCtxShutdown(hLibrary, Context)
  
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x86)
; CursorPosition = 24
; Folding = -
; EnableXP
; Executable = ..\SubClient.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
