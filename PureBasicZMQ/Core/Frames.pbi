;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------
; Multipart (multi-frame) helpers built on SNDMORE / RCVMORE.

; <summary>
; ZmqFramesFree
; </summary>
; <param name="*frames">pointer to ZmqFrameT array</param>
; <param name="frameCount">integer</param>
; <returns>Returns void.</returns>
Procedure ZmqFramesFree(*frames.ZmqFrameT, frameCount.i)
  Protected.i i
  Protected *frame.ZmqFrameT
  
  If *frames = 0 Or frameCount <= 0
    ProcedureReturn
  EndIf
  
  For i = 0 To frameCount - 1
    *frame = *frames + i * SizeOf(ZmqFrameT)
    
    If *frame\Data
      FreeMemory(*frame\Data)
      *frame\Data = 0
    EndIf
    
    *frame\Size = 0
  Next
  
  FreeMemory(*frames)
EndProcedure

; <summary>
; ZmqHasRcvMore
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <returns>Returns 1 if more frames follow, otherwise 0.</returns>
Procedure.i ZmqHasRcvMore(dllInstance.i, socket.i)
  Protected.l more = 0
  Protected.i optvallen = 4
  
  If IsLibrary(dllInstance) = 0 Or ZmqApiCache::Table\Getsockopt = 0
    ProcedureReturn 0
  EndIf
  
  If ZmqApiCache::Table\Getsockopt(socket, #ZMQ_RCVMORE, @more, @optvallen) <> 0
    ProcedureReturn 0
  EndIf
  
  ProcedureReturn more
EndProcedure

; <summary>
; ZmqFrameToStr
; </summary>
; <param name="*frame">pointer</param>
; <returns>Returns UTF-8 string for the frame bytes.</returns>
Procedure.s ZmqFrameToStr(*frame.ZmqFrameT)
  If *frame = 0 Or *frame\Size <= 0 Or *frame\Data = 0
    ProcedureReturn ""
  EndIf
  
  ProcedureReturn PeekS(*frame\Data, *frame\Size, #PB_UTF8)
EndProcedure

; <summary>
; ZmqSendFrames
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="*frames">pointer to ZmqFrameT array</param>
; <param name="frameCount">integer</param>
; <returns>Returns 0 on success, -1 on failure.</returns>
Procedure.i ZmqSendFrames(dllInstance.i, socket.i, *frames.ZmqFrameT, frameCount.i)
  Protected.i i, flags, rc
  Protected *frame.ZmqFrameT
  
  If IsLibrary(dllInstance) = 0 Or ZmqApiCache::Table\SendBuffer = 0
    ProcedureReturn -1
  EndIf
  
  If *frames = 0 Or frameCount <= 0
    ProcedureReturn -1
  EndIf
  
  For i = 0 To frameCount - 1
    *frame = *frames + i * SizeOf(ZmqFrameT)
    
    If i < frameCount - 1
      flags = #ZMQ_SNDMORE
    Else
      flags = 0
    EndIf
    
    rc = ZmqApiCache::Table\SendBuffer(socket, *frame\Data, *frame\Size, flags)
    
    If rc = -1
      ProcedureReturn -1
    EndIf
  Next
  
  ProcedureReturn 0
EndProcedure

; <summary>
; ZmqSendStrings
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="Array texts.s(1)">string array</param>
; <param name="count">integer</param>
; <returns>Returns 0 on success, -1 on failure.</returns>
Procedure.i ZmqSendStrings(dllInstance.i, socket.i, Array texts.s(1), count.i)
  Protected.i i, flags, rc
  
  If IsLibrary(dllInstance) = 0 Or ZmqApiCache::Table\Send = 0
    ProcedureReturn -1
  EndIf
  
  If count <= 0
    ProcedureReturn -1
  EndIf
  
  For i = 0 To count - 1
    If i < count - 1
      flags = #ZMQ_SNDMORE
    Else
      flags = 0
    EndIf
    
    rc = ZmqApiCache::Table\Send(socket, texts(i), Len(texts(i)), flags)
    
    If rc = -1
      ProcedureReturn -1
    EndIf
  Next
  
  ProcedureReturn 0
EndProcedure

; <summary>
; ZmqRecvAllFrames
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="*pFrames">address of pointer that receives ZmqFrameT array</param>
; <param name="*frameCount">receives frame count</param>
; <param name="maxFrames">integer</param>
; <returns>Returns frame count on success, -1 on failure.</returns>
Procedure.i ZmqRecvAllFrames(dllInstance.i, socket.i, *pFrames, *frameCount.Integer, maxFrames.i = #ZMQ_FRAMES_MAX_DFLT)
  Protected.i count = 0
  Protected.i capacity = 0
  Protected *frames.ZmqFrameT = 0
  Protected *frame.ZmqFrameT
  Protected.i rc, size, more
  Protected *data
  Protected msg.ZmqMsgT
  
  If *pFrames
    PokeI(*pFrames, 0)
  EndIf
  
  If *frameCount
    *frameCount\i = 0
  EndIf
  
  If IsLibrary(dllInstance) = 0 Or ZmqApiCache::Table\MsgInit = 0 Or ZmqApiCache::Table\MsgRecv = 0
    ProcedureReturn -1
  EndIf
  
  If maxFrames <= 0
    maxFrames = #ZMQ_FRAMES_MAX_DFLT
  EndIf
  
  Repeat
    If count >= maxFrames
      ZmqFramesFree(*frames, count)
      ProcedureReturn -1
    EndIf
    
    If count >= capacity
      capacity = capacity + 8
      
      If *frames
        *frames = ReAllocateMemory(*frames, capacity * SizeOf(ZmqFrameT))
      Else
        *frames = AllocateMemory(capacity * SizeOf(ZmqFrameT))
      EndIf
      
      If *frames = 0
        ProcedureReturn -1
      EndIf
    EndIf
    
    ZmqApiCache::Table\MsgInit(@msg)
    rc = ZmqApiCache::Table\MsgRecv(@msg, socket, 0)
    
    If rc = -1
      ZmqApiCache::Table\MsgClose(@msg)
      ZmqFramesFree(*frames, count)
      ProcedureReturn -1
    EndIf
    
    size = ZmqApiCache::Table\MsgSize(@msg)
    *data = 0
    
    If size > 0
      *data = AllocateMemory(size)
      
      If *data = 0
        ZmqApiCache::Table\MsgClose(@msg)
        ZmqFramesFree(*frames, count)
        ProcedureReturn -1
      EndIf
      
      CopyMemory(ZmqApiCache::Table\MsgData(@msg), *data, size)
    EndIf
    
    *frame = *frames + count * SizeOf(ZmqFrameT)
    *frame\Data = *data
    *frame\Size = size
    count = count + 1
    
    more = ZmqApiCache::Table\MsgMore(@msg)
    ZmqApiCache::Table\MsgClose(@msg)
  Until more = 0
  
  If *pFrames
    PokeI(*pFrames, *frames)
  Else
    ZmqFramesFree(*frames, count)
    ProcedureReturn -1
  EndIf
  
  If *frameCount
    *frameCount\i = count
  EndIf
  
  ProcedureReturn count
EndProcedure
; IDE Options = PureBasic 5.72 (Windows - x64)
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0
