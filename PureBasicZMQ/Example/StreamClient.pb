;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; ZMQ_STREAM client: connect, learn routing id, then exchange [identity][body].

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

Global lpszServerAddr.s = "tcp://localhost:1704"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Socket.i = ZmqSocket(hLibrary, Context, #ZMQ_STREAM)
  
  ZmqSetsockoptInt(hLibrary, Socket, #ZMQ_STREAM_NOTIFY, 1)
  
  Define Rc.i = ZmqConnect(hLibrary, Socket, lpszServerAddr)
  
  If Rc <> 0
    PrintN("Connect failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    PrintN("STREAM connect: " + lpszServerAddr)
    
    Define NotifyPtr.i = 0
    Define NotifyCount.i
    Define *Notify.ZmqFrameT
    Define *Identity.ZmqFrameT
    Define i.i
    
    If ZmqRecvAllFrames(hLibrary, Socket, @NotifyPtr, @NotifyCount) = -1
      PrintN("Notify recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
    ElseIf NotifyCount < 1
      PrintN("Missing STREAM identity frame")
      ZmqFramesFree(NotifyPtr, NotifyCount)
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
        
        If ZmqSendFrames(hLibrary, Socket, @Out(0), 2) <> 0
          PrintN("Send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        ElseIf ZmqRecvAllFrames(hLibrary, Socket, @ReplyPtr, @ReplyCount) = -1
          PrintN("Recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
        ElseIf ReplyCount < 2
          PrintN("Unexpected reply frames: " + Str(ReplyCount))
          ZmqFramesFree(ReplyPtr, ReplyCount)
        Else
          *Reply = ReplyPtr
          PrintN(ZmqFrameToStr(*Reply + SizeOf(ZmqFrameT)))
          ZmqFramesFree(*Reply, ReplyCount)
        EndIf
        
        FreeMemory(*MsgBuf)
        Delay(50)
      Next
      
      ZmqFramesFree(*Notify, NotifyCount)
    EndIf
  EndIf
  
  ZmqClose(hLibrary, Socket)
  ZmqCtxShutdown(hLibrary, Context)
  CloseConsole()
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\StreamClient.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
