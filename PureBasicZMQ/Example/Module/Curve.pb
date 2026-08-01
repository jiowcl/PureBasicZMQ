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

Global lpszClientAddr.s = "tcp://127.0.0.1:1721"
Global RepDone.i = 0

Procedure TestZmqCurveRepProc(vData.i)
  Protected.i Socket = vData
  Protected.i i
  
  For i = 0 To 2
    Define *lpszBuffer = AllocateMemory(64)
    Define lpszMessage.s = "Curve Hi"
    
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
  
  If ZmqRuntime::Has("curve") = 0
    PrintN("libzmq was built without CURVE support (zmq_has(" + Chr(34) + "curve" + Chr(34) + ") = 0).")
  Else
    Define *lpszServerPublic = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    Define *lpszServerSecret = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    Define *lpszClientPublic = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    Define *lpszClientSecret = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    
    If ZmqSecurity::CurveKeypair(*lpszServerPublic, *lpszServerSecret) <> 0 Or ZmqSecurity::CurveKeypair(*lpszClientPublic, *lpszClientSecret) <> 0
      PrintN("CurveKeypair failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    Else
      Define lpszServerPublic.s = PeekS(*lpszServerPublic, -1, #PB_Ascii)
      Define lpszServerSecret.s = PeekS(*lpszServerSecret, -1, #PB_Ascii)
      Define lpszClientPublic.s = PeekS(*lpszClientPublic, -1, #PB_Ascii)
      Define lpszClientSecret.s = PeekS(*lpszClientSecret, -1, #PB_Ascii)
      
      Define Context.i = ZmqContext::New()
      Define SocketRep.i = ZmqSocket::Socket(Context, #ZMQ_REP)
      Define SocketReq.i = ZmqSocket::Socket(Context, #ZMQ_REQ)
      
      ZmqSocket::SetsockoptInt(SocketRep, #ZMQ_LINGER, 0)
      ZmqSocket::SetsockoptInt(SocketReq, #ZMQ_LINGER, 0)
      ZmqSocket::SetsockoptInt(SocketRep, #ZMQ_RCVTIMEO, 1000)
      ZmqSocket::SetsockoptInt(SocketReq, #ZMQ_RCVTIMEO, 1000)
      ZmqSocket::SetsockoptInt(SocketReq, #ZMQ_SNDTIMEO, 1000)
      
      ZmqSocket::SetsockoptInt(SocketRep, #ZMQ_CURVE_SERVER, 1)
      ZmqSocket::Setsockopt(SocketRep, #ZMQ_CURVE_SECRETKEY, lpszServerSecret, #ZMQ_CURVE_KEYSIZE_Z85)
      
      ZmqSocket::Setsockopt(SocketReq, #ZMQ_CURVE_PUBLICKEY, lpszClientPublic, #ZMQ_CURVE_KEYSIZE_Z85)
      ZmqSocket::Setsockopt(SocketReq, #ZMQ_CURVE_SECRETKEY, lpszClientSecret, #ZMQ_CURVE_KEYSIZE_Z85)
      ZmqSocket::Setsockopt(SocketReq, #ZMQ_CURVE_SERVERKEY, lpszServerPublic, #ZMQ_CURVE_KEYSIZE_Z85)
      
      ZmqSocket::Bind(SocketRep, "tcp://127.0.0.1:1721")
      CreateThread(@TestZmqCurveRepProc(), SocketRep)
      Delay(50)
      
      ZmqSocket::Connect(SocketReq, lpszClientAddr)
      
      PrintN("CURVE REQ/REP on " + lpszClientAddr)
      PrintN("Server Public: " + lpszServerPublic)
      
      Define i.i
      Define ReplyCount.i = 0
      
      For i = 0 To 2
        Define *lpszBuffer = AllocateMemory(64)
        Define lpszMessage.s = "From Curve Client"
        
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
      
      PrintN("Curve replies: " + Str(ReplyCount))
      
      ZmqSocket::Close(SocketReq)
      
      Define wait.i
      For wait = 1 To 50
        If RepDone
          Break
        EndIf
        Delay(100)
      Next
      
      ZmqContext::Term(Context)
    EndIf
    
    FreeMemory(*lpszClientSecret)
    FreeMemory(*lpszClientPublic)
    FreeMemory(*lpszServerSecret)
    FreeMemory(*lpszServerPublic)
  EndIf
  
  Input()
  CloseConsole()
  
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 14
; Folding = -
; EnableXP
; Executable = ..\..\ModuleCurve.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
