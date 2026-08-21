;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; DEALER / ROUTER: async server. ROUTER receives [identity][body] and replies the same way.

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

Global lpszServerAddr.s = "tcp://*:1702"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_ROUTER)
  Define Rc.i = ZmqBind(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Bind failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("ROUTER bind: " + lpszServerAddr)
    
    Define ReplyCount.i = 0
    
    While 1
      Define *Identity = AllocateMemory(256)
      Define *Payload = AllocateMemory(256)
      Define IdentityBytes.i
      Define PayloadBytes.i
      
      IdentityBytes = ZmqRecv(hLibrary, Socket, *Identity, MemorySize(*Identity), 0)
      
      If IdentityBytes = -1
        PrintN("Recv identity failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        PayloadBytes = ZmqRecv(hLibrary, Socket, *Payload, MemorySize(*Payload), 0)
        
        If PayloadBytes = -1
          PrintN("Recv payload failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        Else
          ReplyCount = ReplyCount + 1
          
          Define Request.s = PeekS(*Payload, PayloadBytes, #PB_UTF8)
          Define Reply.s = "ACK #" + Str(ReplyCount) + " for " + Request
          
          PrintN("From [" + PeekS(*Identity, IdentityBytes, #PB_UTF8) + "]: " + Request)
          
          If ZmqSendBuffer(hLibrary, Socket, *Identity, IdentityBytes, #ZMQ_SNDMORE) = -1
            PrintN("Send identity failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
          ElseIf ZmqSend(hLibrary, Socket, Reply, Len(Reply), 0) = -1
            PrintN("Send reply failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
          EndIf
        EndIf
      EndIf
      
      FreeMemory(*Identity)
      FreeMemory(*Payload)
    Wend
  EndIf
  
  ZmqClose(hLibrary, Socket)
  ZmqCtxShutdown(hLibrary, Context)
  
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\RouterServer.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
