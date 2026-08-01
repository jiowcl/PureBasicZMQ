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

Global lpszClientAddr.s = "tcp://127.0.0.1:1720"
Global lpszZapDomain.s = "plain"
Global lpszUsername.s = "admin"
Global lpszPassword.s = "secret"
Global ZapRunning.i = 1
Global RepDone.i = 0
Global ZapDone.i = 0

Procedure.s TestZmqRecvStr(Socket.i)
  Protected *lpszBuffer = AllocateMemory(256)
  Protected.s lpszResult
  Protected.i Rc
  
  Rc = ZmqSocket::Recv(Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0)
  
  If Rc >= 0
    lpszResult = PeekS(*lpszBuffer, Rc, #PB_UTF8)
  EndIf
  
  FreeMemory(*lpszBuffer)
  ProcedureReturn lpszResult
EndProcedure

Procedure TestZmqZapProc(vData.i)
  Protected.i Socket = vData
  
  While ZapRunning
    Define lpszVersion.s = TestZmqRecvStr(Socket)
    
    If lpszVersion = ""
      Continue
    EndIf
    
    Define lpszSequence.s = TestZmqRecvStr(Socket)
    Define lpszDomain.s = TestZmqRecvStr(Socket)
    Define lpszAddress.s = TestZmqRecvStr(Socket)
    Define lpszRoutingId.s = TestZmqRecvStr(Socket)
    Define lpszMechanism.s = TestZmqRecvStr(Socket)
    Define lpszUser.s = TestZmqRecvStr(Socket)
    Define lpszPass.s = TestZmqRecvStr(Socket)
    
    ZmqSocket::Send(Socket, lpszVersion, Len(lpszVersion), #ZMQ_SNDMORE)
    ZmqSocket::Send(Socket, lpszSequence, Len(lpszSequence), #ZMQ_SNDMORE)
    
    If lpszUser = lpszUsername And lpszPass = lpszPassword
      ZmqSocket::Send(Socket, "200", 3, #ZMQ_SNDMORE)
      ZmqSocket::Send(Socket, "OK", 2, #ZMQ_SNDMORE)
      ZmqSocket::Send(Socket, "anonymous", 9, #ZMQ_SNDMORE)
      ZmqSocket::Send(Socket, "", 0, 0)
    Else
      ZmqSocket::Send(Socket, "400", 3, #ZMQ_SNDMORE)
      ZmqSocket::Send(Socket, "Invalid username or password", 28, #ZMQ_SNDMORE)
      ZmqSocket::Send(Socket, "", 0, #ZMQ_SNDMORE)
      ZmqSocket::Send(Socket, "", 0, 0)
    EndIf
  Wend
  
  ZmqSocket::Close(Socket)
  ZapDone = 1
EndProcedure

Procedure TestZmqPlainRepProc(vData.i)
  Protected.i Socket = vData
  Protected.i i
  
  For i = 0 To 2
    Define *lpszBuffer = AllocateMemory(64)
    Define lpszMessage.s = "Plain Hi"
    
    If ZmqSocket::Recv(Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0) < 0
      FreeMemory(*lpszBuffer)
      Break
    EndIf
    
    ZmqSocket::Send(Socket, lpszMessage, Len(lpszMessage), 0)
    FreeMemory(*lpszBuffer)
  Next
  
  ZmqSocket::Close(Socket)
  RepDone = 1
EndProcedure

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  Define SocketZap.i = ZmqSocket::Socket(Context, #ZMQ_REP)
  Define SocketRep.i = ZmqSocket::Socket(Context, #ZMQ_REP)
  Define SocketReq.i = ZmqSocket::Socket(Context, #ZMQ_REQ)
  
  ZmqSocket::SetsockoptInt(SocketZap, #ZMQ_LINGER, 0)
  ZmqSocket::SetsockoptInt(SocketRep, #ZMQ_LINGER, 0)
  ZmqSocket::SetsockoptInt(SocketReq, #ZMQ_LINGER, 0)
  ZmqSocket::SetsockoptInt(SocketZap, #ZMQ_RCVTIMEO, 100)
  ZmqSocket::SetsockoptInt(SocketRep, #ZMQ_RCVTIMEO, 1000)
  ZmqSocket::SetsockoptInt(SocketReq, #ZMQ_RCVTIMEO, 1000)
  ZmqSocket::SetsockoptInt(SocketReq, #ZMQ_SNDTIMEO, 1000)
  
  ; ZAP handler must run in another thread before connect/handshake.
  ZmqSocket::Bind(SocketZap, "inproc://zeromq.zap.01")
  CreateThread(@TestZmqZapProc(), SocketZap)
  Delay(50)
  
  ZmqSocket::Setsockopt(SocketRep, #ZMQ_ZAP_DOMAIN, lpszZapDomain, Len(lpszZapDomain))
  ZmqSocket::SetsockoptInt(SocketRep, #ZMQ_PLAIN_SERVER, 1)
  ZmqSocket::Setsockopt(SocketReq, #ZMQ_PLAIN_USERNAME, lpszUsername, Len(lpszUsername))
  ZmqSocket::Setsockopt(SocketReq, #ZMQ_PLAIN_PASSWORD, lpszPassword, Len(lpszPassword))
  
  ZmqSocket::Bind(SocketRep, "tcp://127.0.0.1:1720")
  CreateThread(@TestZmqPlainRepProc(), SocketRep)
  Delay(50)
  
  ZmqSocket::Connect(SocketReq, lpszClientAddr)
  
  Define Mechanism.l = 0
  ZmqSocket::GetsockoptInt(SocketReq, #ZMQ_MECHANISM, @Mechanism)
  PrintN("Client mechanism: " + Str(Mechanism) + " (PLAIN=1)")
  PrintN("PLAIN REQ/REP on " + lpszClientAddr)
  
  Define i.i
  Define ReplyCount.i = 0
  
  For i = 0 To 2
    Define *lpszBuffer = AllocateMemory(64)
    Define lpszMessage.s = "From Plain Client"
    
    If ZmqSocket::Send(SocketReq, lpszMessage, Len(lpszMessage), 0) < 0
      PrintN("Send failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      FreeMemory(*lpszBuffer)
      Break
    EndIf
    
    If ZmqSocket::Recv(SocketReq, *lpszBuffer, MemorySize(*lpszBuffer), 0) < 0
      PrintN("Recv failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      FreeMemory(*lpszBuffer)
      Break
    EndIf
    
    PrintN("Client Reply: " + PeekS(*lpszBuffer, -1, #PB_UTF8))
    ReplyCount = ReplyCount + 1
    FreeMemory(*lpszBuffer)
  Next
  
  PrintN("Plain replies: " + Str(ReplyCount))
  
  ZmqSocket::Close(SocketReq)
  
  ZapRunning = 0
  
  Define wait.i
  For wait = 1 To 50
    If RepDone And ZapDone
      Break
    EndIf
    Delay(100)
  Next
  
  ZmqContext::Term(Context)
  
  Input()
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModulePlain.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
