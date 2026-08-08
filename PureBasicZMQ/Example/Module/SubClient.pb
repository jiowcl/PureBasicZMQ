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

Global lpszServerAddr.s = "tcp://localhost:1689"

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  Define Socket.i = ZmqSocket::Socket(Context, #ZMQ_SUB)
  Define lpszSubscribe.s = "quotes"
  
  ; Subscribe before connect to reduce missed early messages.
  ZmqSocket::Setsockopt(Socket, #ZMQ_SUBSCRIBE, lpszSubscribe, Len(lpszSubscribe))
  
  Define Rc.i = ZmqSocket::Connect(Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Connect failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  Else
    PrintN("Connected: " + lpszServerAddr + " (subscribe=" + lpszSubscribe + ")")
    
    While 1
      Define *lpszTopicBuffer = AllocateMemory(256)
      Define *lpszBuffer = AllocateMemory(256)
      Define TopicBytes.i
      Define MessageBytes.i
      
      TopicBytes = ZmqSocket::Recv(Socket, *lpszTopicBuffer, MemorySize(*lpszTopicBuffer), 0)
      
      If TopicBytes = -1
        PrintN("Recv topic failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      Else
        MessageBytes = ZmqSocket::Recv(Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
        
        If MessageBytes = -1
          PrintN("Recv message failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
        Else
          PrintN(PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
        EndIf
      EndIf
      
      FreeMemory(*lpszTopicBuffer)
      FreeMemory(*lpszBuffer)
    Wend
  EndIf
  
  ZmqSocket::Close(Socket)
  ZmqContext::Shutdown(Context)
  
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModuleSubClient.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
