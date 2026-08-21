;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; ZMQ_STREAM server: raw TCP via ZeroMQ framing [identity][body].

EnableExplicit

IncludeFile "../Core/ZeroMQ.pbi"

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

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_STREAM)
  
  ZmqSetsockoptInt(hLibrary, Socket, #ZMQ_STREAM_NOTIFY, 1)
  
  Define Rc.i = ZmqBind(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Bind failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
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
      
      If ZmqRecvAllFrames(hLibrary, Socket, @FramesPtr, @FrameCount) = -1
        PrintN("Recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        Continue
      EndIf
      
      *Frames = FramesPtr
      
      If FrameCount < 2
        PrintN("Unexpected frame count: " + Str(FrameCount))
        ZmqFramesFree(*Frames, FrameCount)
        Continue
      EndIf
      
      *Identity = *Frames
      *Body = *Frames + SizeOf(ZmqFrameT)
      
      If *Body\Size = 0
        PrintN("Peer connected/disconnected (id bytes=" + Str(*Identity\Size) + ")")
      Else
        Reply = "STREAM-ACK: " + ZmqFrameToStr(*Body)
        *ReplyBuf = AllocateMemory(Len(Reply))
        PokeS(*ReplyBuf, Reply, -1, #PB_Ascii)
        
        PrintN("From stream peer: " + ZmqFrameToStr(*Body))
        
        Out(0)\Data = *Identity\Data
        Out(0)\Size = *Identity\Size
        Out(1)\Data = *ReplyBuf
        Out(1)\Size = Len(Reply)
        
        If ZmqSendFrames(hLibrary, Socket, @Out(0), 2) <> 0
          PrintN("Send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        EndIf
        
        FreeMemory(*ReplyBuf)
      EndIf
      
      ZmqFramesFree(*Frames, FrameCount)
    Wend
  EndIf
  
  ZmqClose(hLibrary, Socket)
  ZmqCtxShutdown(hLibrary, Context)
  CloseConsole()
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\StreamServer.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
