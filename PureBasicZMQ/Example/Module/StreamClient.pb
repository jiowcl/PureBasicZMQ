;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; ZMQ_STREAM client: connect, learn routing id, then exchange [identity][body].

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

Global lpszServerAddr.s = "tcp://localhost:1704"

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  Define Socket.i = ZmqSocket::Socket(Context, #ZMQ_STREAM)
  
  ZmqSocket::SetsockoptInt(Socket, #ZMQ_STREAM_NOTIFY, 1)
  
  Define Rc.i = ZmqSocket::Connect(Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Connect failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  Else
    PrintN("STREAM connect: " + lpszServerAddr)
    
    Define NotifyPtr.i = 0
    Define NotifyCount.i
    Define *Notify.ZmqFrameT
    Define *Identity.ZmqFrameT
    Define i.i
    
    If ZmqFrames::RecvAllFrames(Socket, @NotifyPtr, @NotifyCount) = -1
      PrintN("Notify recv failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    ElseIf NotifyCount < 1
      PrintN("Missing STREAM identity frame")
      ZmqFrames::FramesFree(NotifyPtr, NotifyCount)
    Else
      *Notify = NotifyPtr
      *Identity = *Notify
      PrintN("Got routing id (" + Str(*Identity\Size) + " bytes)")
      
      For i = 1 To 5
        Define Message.s = "Hello #" + Str(i)
        Define *MsgBuf = AllocateMemory(Len(Message))
        Dim Out.ZmqFrameT(1)
        Define ReplyPtr.i = 0
        Define ReplyCount.i
        Define *Reply.ZmqFrameT
        
        PokeS(*MsgBuf, Message, -1, #PB_Ascii)
        
        Out(0)\Data = *Identity\Data
        Out(0)\Size = *Identity\Size
        Out(1)\Data = *MsgBuf
        Out(1)\Size = Len(Message)
        
        If ZmqFrames::SendFrames(Socket, @Out(0), 2) <> 0
          PrintN("Send failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
        ElseIf ZmqFrames::RecvAllFrames(Socket, @ReplyPtr, @ReplyCount) = -1
          PrintN("Recv failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
        ElseIf ReplyCount < 2
          PrintN("Unexpected reply frames: " + Str(ReplyCount))
          ZmqFrames::FramesFree(ReplyPtr, ReplyCount)
        Else
          *Reply = ReplyPtr
          PrintN(ZmqFrames::FrameToStr(*Reply + SizeOf(ZmqFrameT)))
          ZmqFrames::FramesFree(*Reply, ReplyCount)
        EndIf
        
        FreeMemory(*MsgBuf)
        Delay(50)
      Next
      
      ZmqFrames::FramesFree(*Notify, NotifyCount)
    EndIf
  EndIf
  
  ZmqSocket::Close(Socket)
  ZmqContext::Shutdown(Context)
  CloseConsole()
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\..\ModuleStreamClient.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
