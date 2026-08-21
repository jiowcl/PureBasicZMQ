;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; Multipart helpers: SendStrings / RecvAllFrames over PAIR.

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

Global lpszServerAddr.s = "tcp://*:1705"
Global lpszClientAddr.s = "tcp://localhost:1705"

ProcedureC FramesServerProc(vData.i)
  Protected.i Socket = vData
  Protected.i FramesPtr, FrameCount, i
  Protected *Frames.ZmqFrameT
  
  PrintN("Frames server ready")
  
  While 1
    FramesPtr = 0
    
    If ZmqFrames::RecvAllFrames(Socket, @FramesPtr, @FrameCount) = -1
      PrintN("RecvAllFrames failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      Break
    EndIf
    
    *Frames = FramesPtr
    PrintN("Received " + Str(FrameCount) + " frames:")
    
    For i = 0 To FrameCount - 1
      PrintN("  [" + Str(i) + "] " + ZmqFrames::FrameToStr(*Frames + i * SizeOf(ZmqFrameT)))
    Next
    
    Dim Reply.s(2)
    Reply(0) = "ACK"
    Reply(1) = Str(FrameCount)
    Reply(2) = "frames"
    
    If ZmqFrames::SendStrings(Socket, Reply(), 3) <> 0
      PrintN("SendStrings failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    EndIf
    
    ZmqFrames::FramesFree(*Frames, FrameCount)
  Wend
EndProcedure

If DllOpen(lpszLibZmqDll)
  OpenConsole()
  
  Define Context.i = ZmqContext::New()
  Define Server.i = ZmqSocket::Socket(Context, #ZMQ_PAIR)
  Define Client.i = ZmqSocket::Socket(Context, #ZMQ_PAIR)
  
  If ZmqSocket::Bind(Server, lpszServerAddr) <> 0
    PrintN("Bind failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  ElseIf ZmqSocket::Connect(Client, lpszClientAddr) <> 0
    PrintN("Connect failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
  Else
    Define thread.i = ZmqHelper::Threadstart(@FramesServerProc(), Server)
    Delay(200)
    
    Dim Parts.s(2)
    Parts(0) = "alpha"
    Parts(1) = "beta"
    Parts(2) = "gamma"
    
    If ZmqFrames::SendStrings(Client, Parts(), 3) <> 0
      PrintN("Client send failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
    Else
      Define ReplyPtr.i = 0
      Define ReplyCount.i
      Define i.i
      Define *Reply.ZmqFrameT
      
      If ZmqFrames::RecvAllFrames(Client, @ReplyPtr, @ReplyCount) = -1
        PrintN("Client recv failed: " + ZmqRuntime::Strerror(ZmqRuntime::Errno()))
      Else
        *Reply = ReplyPtr
        PrintN("Client got reply (" + Str(ReplyCount) + " frames):")
        
        For i = 0 To ReplyCount - 1
          PrintN("  [" + Str(i) + "] " + ZmqFrames::FrameToStr(*Reply + i * SizeOf(ZmqFrameT)))
        Next
        
        ZmqFrames::FramesFree(*Reply, ReplyCount)
      EndIf
    EndIf
    
    Delay(200)
    ZmqHelper::Threadclose(thread)
  EndIf
  
  ZmqSocket::Close(Client)
  ZmqSocket::Close(Server)
  ZmqContext::Shutdown(Context)
  CloseConsole()
  DllClose()
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\..\ModuleFrames.exe
; CurrentDirectory = ..\..\
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
