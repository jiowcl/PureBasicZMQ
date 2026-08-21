;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; Multipart helpers: SendStrings / RecvAllFrames over PAIR.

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

Global lpszServerAddr.s = "tcp://*:1705"
Global lpszClientAddr.s = "tcp://localhost:1705"

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

ProcedureC FramesServerProc(vData.i)
  Protected.i Socket = vData
  Protected.i FramesPtr, FrameCount, i
  Protected *Frames.ZmqFrameT
  
  PrintN("Frames server ready")
  
  While 1
    FramesPtr = 0
    
    If ZmqRecvAllFrames(hLibrary, Socket, @FramesPtr, @FrameCount) = -1
      PrintN("RecvAllFrames failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Break
    EndIf
    
    *Frames = FramesPtr
    PrintN("Received " + Str(FrameCount) + " frames:")
    
    For i = 0 To FrameCount - 1
      PrintN("  [" + Str(i) + "] " + ZmqFrameToStr(*Frames + i * SizeOf(ZmqFrameT)))
    Next
    
    Dim Reply.s(2)
    Reply(0) = "ACK"
    Reply(1) = Str(FrameCount)
    Reply(2) = "frames"
    
    If ZmqSendStrings(hLibrary, Socket, Reply(), 3) <> 0
      PrintN("SendStrings failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
    EndIf
    
    ZmqFramesFree(*Frames, FrameCount)
  Wend
EndProcedure

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  Define Server.i = ZmqSocket(hLibrary, Context, #ZMQ_PAIR)
  Define Client.i = ZmqSocket(hLibrary, Context, #ZMQ_PAIR)
  
  If ZmqBind(hLibrary, Server, lpszServerAddr) <> 0
    PrintN("Bind failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  ElseIf ZmqConnect(hLibrary, Client, lpszClientAddr) <> 0
    PrintN("Connect failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
  Else
    Define thread.i = ZmqThreadstart(hLibrary, @FramesServerProc(), Server)
    Delay(200)
    
    Dim Parts.s(2)
    Parts(0) = "alpha"
    Parts(1) = "beta"
    Parts(2) = "gamma"
    
    If ZmqSendStrings(hLibrary, Client, Parts(), 3) <> 0
      PrintN("Client send failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
    Else
      Define ReplyPtr.i = 0
      Define ReplyCount.i
      Define i.i
      Define *Reply.ZmqFrameT
      
      If ZmqRecvAllFrames(hLibrary, Client, @ReplyPtr, @ReplyCount) = -1
        PrintN("Client recv failed: " + ZmqStrerror(hLibrary, ZmqErrno(hLibrary)))
      Else
        *Reply = ReplyPtr
        PrintN("Client got reply (" + Str(ReplyCount) + " frames):")
        
        For i = 0 To ReplyCount - 1
          PrintN("  [" + Str(i) + "] " + ZmqFrameToStr(*Reply + i * SizeOf(ZmqFrameT)))
        Next
        
        ZmqFramesFree(*Reply, ReplyCount)
      EndIf
    EndIf
    
    Delay(200)
    ZmqThreadclose(hLibrary, thread)
  EndIf
  
  ZmqClose(hLibrary, Client)
  ZmqClose(hLibrary, Server)
  ZmqCtxShutdown(hLibrary, Context)
  CloseConsole()
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; Executable = ..\Frames.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
