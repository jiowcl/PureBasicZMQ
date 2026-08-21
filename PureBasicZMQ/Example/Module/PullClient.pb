;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; PUSH / PULL pipeline: worker (PULL connect) receives work units.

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

Global lpszServerAddr.s = "tcp://localhost:1701"

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  Define Socket.i = ZmqSocket::Socket(Context, #ZMQ_PULL)
  Define Rc.i = ZmqSocket::Connect(Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Connect failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  Else
    PrintN("PULL connect: " + lpszServerAddr)
    
    While 1
      Define *lpszBuffer = AllocateMemory(256)
      Define MessageBytes.i = ZmqSocket::Recv(Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
      
      If MessageBytes = -1
        PrintN("Recv failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      Else
        PrintN("Pulled: " + PeekS(*lpszBuffer, MessageBytes, #PB_UTF8))
      EndIf
      
      FreeMemory(*lpszBuffer)
    Wend
  EndIf
  
  ZmqSocket::Close(Socket)
  ZmqContext::Shutdown(Context)
  
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\..\ModulePullClient.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
