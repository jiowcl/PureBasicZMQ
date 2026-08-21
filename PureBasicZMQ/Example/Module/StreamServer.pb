;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; ZMQ_STREAM server: raw TCP via ZeroMQ framing [identity][body].

EnableExplicit

IncludeFile "../../Core/Enums.pbi"
IncludeFile "../../Core/ZeroMQWrapper.pbi"

UseModule ZeroMQWrapper

Global lpszCurrentDir.s = GetCurrentDirectory()

CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
  Global lpszLibZmqDir.s = "Library/x64"
  Global lpszLibZmqDll.s = lpszCurrentDir + lpszLibZmqDir + "/libzmq.dll"
  SetCurrentDirectory(lpszCurrentDir + lpszLibZmqDir)
CompilerElse
  Global lpszLibZmqDir.s = "Library/x86"
  Global lpszLibZmqDll.s = lpszCurrentDir + lpszLibZmqDir + "/libzmq.dll"
  SetCurrentDirectory(lpszCurrentDir + lpszLibZmqDir)
CompilerEndIf

Global lpszServerAddr.s = "tcp://*:1704"

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  Define Socket.i = ZmqSocket::Socket(Context, #ZMQ_STREAM)
  
  ZmqSocket::SetsockoptInt(Socket, #ZMQ_STREAM_NOTIFY, 1)
  
  Define Rc.i = ZmqSocket::Bind(Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Bind failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  Else
    PrintN("STREAM bind: " + lpszServerAddr)
    
    While 1
      Define FramesPtr.i = 0
      Define FrameCount.i
      Define *Frames.ZmqFrameT
      Define *Identity.ZmqFrameT
      Define *Body.ZmqFrameT
      Dim Out.ZmqFrameT(1)
      Define Reply.s
      Define *ReplyBuf
      
      If ZmqFrames::RecvAllFrames(Socket, @FramesPtr, @FrameCount) = -1
        PrintN("Recv failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
        Continue
      EndIf
      
      *Frames = FramesPtr
      
      If FrameCount < 2
        PrintN("Unexpected frame count: " + Str(FrameCount))
        ZmqFrames::FramesFree(*Frames, FrameCount)
        Continue
      EndIf
      
      *Identity = *Frames
      *Body = *Frames + SizeOf(ZmqFrameT)
      
      If *Body\Size = 0
        PrintN("Peer connected/disconnected (id bytes=" + Str(*Identity\Size) + ")")
      Else
        Reply = "STREAM-ACK: " + ZmqFrames::FrameToStr(*Body)
        *ReplyBuf = AllocateMemory(Len(Reply))
        PokeS(*ReplyBuf, Reply, -1, #PB_Ascii)
        
        PrintN("From stream peer: " + ZmqFrames::FrameToStr(*Body))
        
        Out(0)\Data = *Identity\Data
        Out(0)\Size = *Identity\Size
        Out(1)\Data = *ReplyBuf
        Out(1)\Size = Len(Reply)
        
        If ZmqFrames::SendFrames(Socket, @Out(0), 2) <> 0
          PrintN("Send failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
        EndIf
        
        FreeMemory(*ReplyBuf)
      EndIf
      
      ZmqFrames::FramesFree(*Frames, FrameCount)
    Wend
  EndIf
  
  ZmqSocket::Close(Socket)
  ZmqContext::Shutdown(Context)
  CloseConsole()
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\..\ModuleStreamServer.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
