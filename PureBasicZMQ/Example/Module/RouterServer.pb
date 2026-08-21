;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; DEALER / ROUTER: async server. ROUTER receives [identity][body] and replies the same way.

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

Global lpszServerAddr.s = "tcp://*:1702"

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  Define Socket.i = ZmqSocket::Socket(Context, #ZMQ_ROUTER)
  Define Rc.i = ZmqSocket::Bind(Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Bind failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  Else
    PrintN("ROUTER bind: " + lpszServerAddr)
    
    Define ReplyCount.i = 0
    
    While 1
      Define *Identity = AllocateMemory(256)
      Define *Payload = AllocateMemory(256)
      Define IdentityBytes.i
      Define PayloadBytes.i
      
      IdentityBytes = ZmqSocket::Recv(Socket, *Identity, MemorySize(*Identity), 0)
      
      If IdentityBytes = -1
        PrintN("Recv identity failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      Else
        PayloadBytes = ZmqSocket::Recv(Socket, *Payload, MemorySize(*Payload), 0)
        
        If PayloadBytes = -1
          PrintN("Recv payload failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
        Else
          ReplyCount = ReplyCount + 1
          
          Define Request.s = PeekS(*Payload, PayloadBytes, #PB_UTF8)
          Define Reply.s = "ACK #" + Str(ReplyCount) + " for " + Request
          
          PrintN("From [" + PeekS(*Identity, IdentityBytes, #PB_UTF8) + "]: " + Request)
          
          If ZmqSocket::SendBuffer(Socket, *Identity, IdentityBytes, #ZMQ_SNDMORE) = -1
            PrintN("Send identity failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
          ElseIf ZmqSocket::Send(Socket, Reply, Len(Reply), 0) = -1
            PrintN("Send reply failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
          EndIf
        EndIf
      EndIf
      
      FreeMemory(*Identity)
      FreeMemory(*Payload)
    Wend
  EndIf
  
  ZmqSocket::Close(Socket)
  ZmqContext::Shutdown(Context)
  
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\..\ModuleRouterServer.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
