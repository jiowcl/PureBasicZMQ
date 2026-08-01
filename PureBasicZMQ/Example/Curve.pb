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

Global lpszClientAddr.s = "tcp://127.0.0.1:1721"
Global RepDone.i = 0

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

Procedure TestZmqCurveRepProc(vData.i)
  Protected.i Socket = vData
  Protected.i i
  
  For i = 0 To 2
    Define *lpszBuffer = AllocateMemory(64)
    Define lpszMessage.s = "Curve Hi"
    
    If ZmqRecv(hLibrary, Socket, *lpszBuffer, MemorySize(*lpszBuffer), 0) < 0
      FreeMemory(*lpszBuffer)
      Break
    EndIf
    
    ZmqSend(hLibrary, Socket, lpszMessage, Len(lpszMessage), 0)
    FreeMemory(*lpszBuffer)
  Next
  
  ZmqClose(hLibrary, Socket)
  RepDone = 1
EndProcedure

If hLibrary
  OpenConsole()
  
  If ZmqHas(hLibrary, "curve") = 0
    PrintN("libzmq was built without CURVE support (zmq_has(" + Chr(34) + "curve" + Chr(34) + ") = 0).")
  Else
    Define *lpszServerPublic = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    Define *lpszServerSecret = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    Define *lpszClientPublic = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    Define *lpszClientSecret = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
    
    If ZmqCurveKeypair(hLibrary, *lpszServerPublic, *lpszServerSecret) <> 0 Or ZmqCurveKeypair(hLibrary, *lpszClientPublic, *lpszClientSecret) <> 0
      PrintN("CurveKeypair failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
    Else
      Define lpszServerPublic.s = PeekS(*lpszServerPublic, -1, #PB_Ascii)
      Define lpszServerSecret.s = PeekS(*lpszServerSecret, -1, #PB_Ascii)
      Define lpszClientPublic.s = PeekS(*lpszClientPublic, -1, #PB_Ascii)
      Define lpszClientSecret.s = PeekS(*lpszClientSecret, -1, #PB_Ascii)
      
      Define Context.i = ZmqCtxNew(hLibrary)
      Define SocketRep.i = ZmqSocket(hLibrary, Context, #ZMQ_REP)
      Define SocketReq.i = ZmqSocket(hLibrary, Context, #ZMQ_REQ)
      
      ZmqSetsockoptInt(hLibrary, SocketRep, #ZMQ_LINGER, 0)
      ZmqSetsockoptInt(hLibrary, SocketReq, #ZMQ_LINGER, 0)
      ZmqSetsockoptInt(hLibrary, SocketRep, #ZMQ_RCVTIMEO, 1000)
      ZmqSetsockoptInt(hLibrary, SocketReq, #ZMQ_RCVTIMEO, 1000)
      ZmqSetsockoptInt(hLibrary, SocketReq, #ZMQ_SNDTIMEO, 1000)
      
      ZmqSetsockoptInt(hLibrary, SocketRep, #ZMQ_CURVE_SERVER, 1)
      ZmqSetsockopt(hLibrary, SocketRep, #ZMQ_CURVE_SECRETKEY, lpszServerSecret, #ZMQ_CURVE_KEYSIZE_Z85)
      
      ZmqSetsockopt(hLibrary, SocketReq, #ZMQ_CURVE_PUBLICKEY, lpszClientPublic, #ZMQ_CURVE_KEYSIZE_Z85)
      ZmqSetsockopt(hLibrary, SocketReq, #ZMQ_CURVE_SECRETKEY, lpszClientSecret, #ZMQ_CURVE_KEYSIZE_Z85)
      ZmqSetsockopt(hLibrary, SocketReq, #ZMQ_CURVE_SERVERKEY, lpszServerPublic, #ZMQ_CURVE_KEYSIZE_Z85)
      
      ZmqBind(hLibrary, SocketRep, "tcp://127.0.0.1:1721")
      CreateThread(@TestZmqCurveRepProc(), SocketRep)
      Delay(50)
      
      ZmqConnect(hLibrary, SocketReq, lpszClientAddr)
      
      PrintN("CURVE REQ/REP on " + lpszClientAddr)
      PrintN("Server Public: " + lpszServerPublic)
      
      Define i.i
      Define ReplyCount.i = 0
      
      For i = 0 To 2
        Define *lpszBuffer = AllocateMemory(64)
        Define lpszMessage.s = "From Curve Client"
        
        If ZmqSend(hLibrary, SocketReq, lpszMessage, Len(lpszMessage), 0) < 0
          PrintN("Send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
          FreeMemory(*lpszBuffer)
          Break
        EndIf
        
        If ZmqRecv(hLibrary, SocketReq, *lpszBuffer, MemorySize(*lpszBuffer), 0) < 0
          PrintN("Recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
          FreeMemory(*lpszBuffer)
          Break
        EndIf
        
        PrintN("Client Reply: " + PeekS(*lpszBuffer, -1, #PB_UTF8))
        ReplyCount = ReplyCount + 1
        FreeMemory(*lpszBuffer)
      Next
      
      PrintN("Curve replies: " + Str(ReplyCount))
      
      ZmqClose(hLibrary, SocketReq)
      
      Define wait.i
      For wait = 1 To 50
        If RepDone
          Break
        EndIf
        Delay(100)
      Next
      
      ZmqCtxTerm(hLibrary, Context)
    EndIf
    
    FreeMemory(*lpszClientSecret)
    FreeMemory(*lpszClientPublic)
    FreeMemory(*lpszServerSecret)
    FreeMemory(*lpszServerPublic)
  EndIf
  
  Input()
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 11
; Folding = -
; EnableXP
; Executable = ..\Curve.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
