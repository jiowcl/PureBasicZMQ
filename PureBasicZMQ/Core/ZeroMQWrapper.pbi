;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

CompilerIf #PB_Compiler_Version < 520
  CompilerWarning "PureBasic 5.2.0 Version Required."
CompilerEndIf

XIncludeFile "ApiCache.pbi"

; Declare Module ZeroMQWrapper
DeclareModule ZeroMQWrapper
  Global dllInstance.i
  
  Declare.i DllOpen(lpszDllPath.s)
  Declare.i DllClose()
EndDeclareModule

; Declare Module ZmqRuntime
DeclareModule ZmqRuntime 
  Declare.i Errno()
  Declare.s Strerror(errnum.i)
  Declare Version(*major.Integer, *minor.Integer, *patch.Integer)
  Declare.i Has(capability.s)
EndDeclareModule

; Declare Module ZmqContext
DeclareModule ZmqContext
  Declare.i New()
  Declare.i Term(context.i)
  Declare.i Shutdown(context.i)
  Declare.i Set(context.i, option.i, optval.i)
  Declare.i Get(context.i, option.i)
EndDeclareModule

; Declare Module ZmqSocket
DeclareModule ZmqSocket
  Declare.i Socket(s.i, type.i)
  Declare.i SocketMonitor(socket.i, addr.s, events.i)
  Declare.i Bind(socket.i, addr.s)
  Declare.i UnBind(socket.i, addr.s)
  Declare.i Recv(socket.i, *buf, len.i, flags.i)
  Declare.i Send(socket.i, buf.s, len.i, flags.i)
  Declare.i SendConst(socket.i, buf.s, len.i, flags.i)
  Declare.i SendBuffer(socket.i, *buf, len.i, flags.i)
  Declare.i SendConstBuffer(socket.i, *buf, len.i, flags.i)
  Declare.i Connect(socket.i, addr.s)
  Declare.i DisConnect(socket.i, addr.s)
  Declare.i Setsockopt(socket.i, option.i, optval.s, optvallen.i)
  Declare.i SetsockoptPtr(socket.i, option.i, *optval, optvallen.i)
  Declare.i SetsockoptInt(socket.i, option.i, optval.i)
  Declare.i Getsockopt(socket.i, option.i, *optval, *optvallen)
  Declare.i GetsockoptInt(socket.i, option.i, *optval.Long)
  Declare.i Close(socket.i)
EndDeclareModule

; Declare Module ZmqMsg
DeclareModule ZmqMsg
  IncludeFile "Enums.pbi"
    
  Declare.i Init(*msg.ZmqMsgT)
  Declare.i InitSize(*msg.ZmqMsgT, size.i)
  Declare.i InitData(*msg.ZmqMsgT, vData.i, size.i, *ffn.ZmqFreeFnProc, hint.i)
  Declare.i Send(*msg.ZmqMsgT, socket.i, flags.i)
  Declare.i Recv(*msg.ZmqMsgT, socket.i, flags.i)
  Declare.i Close(*msg.ZmqMsgT)
  Declare.i Move(*destmsg.ZmqMsgT, *srcmsg.ZmqMsgT)
  Declare.i Copy(*destmsg.ZmqMsgT, *srcmsg.ZmqMsgT)
  Declare.i ZData(*msg.ZmqMsgT)
  Declare.i Size(*msg.ZmqMsgT)
  Declare.i More(*msg.ZmqMsgT)
  Declare.i Get(*msg.ZmqMsgT, property.i)
  Declare.i Set(*msg.ZmqMsgT, property.i, optval.i)
  Declare.s Gets(*msg.ZmqMsgT, property.s)
EndDeclareModule

; Declare Module ZmqPoll
DeclareModule ZmqPoll
  IncludeFile "Enums.pbi"
  
  Declare.i Poll(*items.ZmqPollItemT, nitems.i, timeout.l)
EndDeclareModule

; Declare Module ZmqProxy
DeclareModule ZmqProxy
  Declare.i Proxy(frontend.i, backend.i, capture.i)
  Declare.i Steerable(frontend.i, backend.i, capture.i, control.i)
EndDeclareModule

; Declare Module ZmqSecurity
DeclareModule ZmqSecurity
  IncludeFile "Enums.pbi"
  
  Declare.i Z85Encode(*dest, *data, size.i)
  Declare.i Z85Decode(*dest, string.s)
  Declare.s Z85EncodeStr(*data, size.i)
  Declare.i Z85DecodeStr(string.s, *dest, destSize.i)
  Declare.i CurveKeypair(*z85Public, *z85Secret)
  Declare.i CurvePublic(*z85Public, z85Secret.s)
  Declare.s CurvePublicStr(z85Secret.s)
EndDeclareModule

; Declare Module ZmqFrames
DeclareModule ZmqFrames
  IncludeFile "Enums.pbi"
  
  Declare FramesFree(*frames.ZmqFrameT, frameCount.i)
  Declare.i HasRcvMore(socket.i)
  Declare.s FrameToStr(*frame.ZmqFrameT)
  Declare.i SendFrames(socket.i, *frames.ZmqFrameT, frameCount.i)
  Declare.i SendStrings(socket.i, Array texts.s(1), count.i)
  Declare.i RecvAllFrames(socket.i, *pFrames, *frameCount.Integer, maxFrames.i = #ZMQ_FRAMES_MAX_DFLT)
EndDeclareModule

; Declare Module ZmqHelper
DeclareModule ZmqHelper
  IncludeFile "Enums.pbi"
  
  Declare.i StopwatchStart()
  Declare.l StopwatchIntermediate(watch_.i)
  Declare.l StopwatchStop(watch_.i)
    
  Declare Sleep(seconds_.i)
  Declare.i Threadstart(*func_.ZmqThreadFnProc, arg_.i)
  Declare Threadclose(thread_.i)
EndDeclareModule

; Module ZeroMQWrapper
Module ZeroMQWrapper
  IncludeFile "LibDll.pbi"
  
  ; <summary>
  ; DllOpen
  ; </summary>
  ; <param name="lpszDllPath">string</param>
  ; <returns>Returns integer.</returns>
  Procedure.i DllOpen(lpszDllPath.s)
    If IsLibrary(dllInstance)
      ProcedureReturn dllInstance
    EndIf
    
    dllInstance = ZmqDllOpen(lpszDllPath)
    
    ProcedureReturn dllInstance
  EndProcedure
  
  ; <summary>
  ; DllClose
  ; </summary>
  ; <returns>Returns integer.</returns>
  Procedure.i DllClose()
    ProcedureReturn ZmqDllClose(dllInstance)
  EndProcedure
EndModule

; Module ZmqRuntime
Module ZmqRuntime
  IncludeFile "Runtime.pbi"
  
  ; <summary>
  ; Errno
  ; </summary>
  ; <returns>Returns integer.</returns>
  Procedure.i Errno()
    ProcedureReturn ZmqErrno(ZeroMQWrapper::dllInstance)
  EndProcedure
  
  ; <summary>
  ; Strerror
  ; </summary>
  ; <param name="errnum">integer</param>
  ; <returns>Returns string.</returns>
  Procedure.s Strerror(errnum.i)
    ProcedureReturn ZmqStrerror(ZeroMQWrapper::dllInstance, errnum)
  EndProcedure
  
  ; <summary>
  ; Version
  ; </summary>
  ; <param name="major">pointer</param>
  ; <param name="minor">pointer</param>
  ; <param name="patch">pointer</param>
  ; <returns>Returns void.</returns>
  Procedure Version(*major.Integer, *minor.Integer, *patch.Integer)
    ZmqVersion(ZeroMQWrapper::dllInstance, *major, *minor, *patch)
  EndProcedure
  
  ; <summary>
  ; Has
  ; </summary>
  ; <param name="capability">string</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Has(capability.s)
    ProcedureReturn ZmqHas(ZeroMQWrapper::dllInstance, capability)
  EndProcedure
EndModule

; Module ZmqContext
Module ZmqContext
  IncludeFile "Context.pbi"
  
  UseModule ZeroMQWrapper
  
  ; <summary>
  ; New
  ; </summary>
  ; <returns>Returns integer.</returns>
  Procedure.i New()
    ProcedureReturn ZmqCtxNew(ZeroMQWrapper::dllInstance)
  EndProcedure
  
  ; <summary>
  ; Term
  ; </summary>
  ; <param name="context">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Term(context.i)
    ProcedureReturn ZmqCtxTerm(ZeroMQWrapper::dllInstance, context)
  EndProcedure
  
  ; <summary>
  ; Shutdown
  ; </summary>
  ; <param name="context">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Shutdown(context.i)
    ProcedureReturn ZmqCtxShutdown(ZeroMQWrapper::dllInstance, context)
  EndProcedure
  
  ; <summary>
  ; Set
  ; </summary>
  ; <param name="context">integer</param>
  ; <param name="option">integer</param>
  ; <param name="optval">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Set(context.i, option.i, optval.i)
    ProcedureReturn ZmqCtxSet(ZeroMQWrapper::dllInstance, context, option, optval)
  EndProcedure
  
  ; <summary>
  ; Get
  ; </summary>
  ; <param name="context">integer</param>
  ; <param name="option">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Get(context.i, option.i)
    ProcedureReturn ZmqCtxGet(ZeroMQWrapper::dllInstance, context, option)
  EndProcedure
EndModule

; Module ZmqSocket
Module ZmqSocket
  IncludeFile "Socket.pbi"
  
  UseModule ZeroMQWrapper
  
  ; <summary>
  ; Socket
  ; </summary>
  ; <param name="s">integer</param>
  ; <param name="type">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Socket(s.i, type.i)
    ProcedureReturn ZmqSocket(ZeroMQWrapper::dllInstance, s, type)
  EndProcedure
  
  ; <summary>
  ; SocketMonitor
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="addr">string</param>
  ; <param name="events">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i SocketMonitor(socket.i, addr.s, events.i)
    ProcedureReturn ZmqSocketMonitor(ZeroMQWrapper::dllInstance, socket, addr, events)
  EndProcedure
  
  ; <summary>
  ; Bind
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="addr">string</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Bind(socket.i, addr.s)
    ProcedureReturn ZmqBind(ZeroMQWrapper::dllInstance, socket, addr)
  EndProcedure
  
  ; <summary>
  ; UnBind
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="addr">string</param>
  ; <returns>Returns integer.</returns>
  Procedure.i UnBind(socket.i, addr.s)
    ProcedureReturn ZmqUnBind(ZeroMQWrapper::dllInstance, socket, addr)
  EndProcedure
  
  ; <summary>
  ; Recv
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="*buf">pointer</param>
  ; <param name="len">integer</param>
  ; <param name="flags">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Recv(socket.i, *buf, len.i, flags.i)
    ProcedureReturn ZmqRecv(ZeroMQWrapper::dllInstance, socket, *buf, len, flags)
  EndProcedure
  
  ; <summary>
  ; Send
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="buf">string</param>
  ; <param name="len">integer</param>
  ; <param name="flags">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Send(socket.i, buf.s, len.i, flags.i)
    ProcedureReturn ZmqSend(ZeroMQWrapper::dllInstance, socket, buf, len, flags)
  EndProcedure
  
  ; <summary>
  ; SendConst
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="buf">string</param>
  ; <param name="len">integer</param>
  ; <param name="flags">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i SendConst(socket.i, buf.s, len.i, flags.i)
    ProcedureReturn ZmqSendConst(ZeroMQWrapper::dllInstance, socket, buf, len, flags)
  EndProcedure
  
  ; <summary>
  ; SendBuffer
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="*buf">pointer</param>
  ; <param name="len">integer</param>
  ; <param name="flags">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i SendBuffer(socket.i, *buf, len.i, flags.i)
    ProcedureReturn ZmqSendBuffer(ZeroMQWrapper::dllInstance, socket, *buf, len, flags)
  EndProcedure
  
  ; <summary>
  ; SendConstBuffer
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="*buf">pointer</param>
  ; <param name="len">integer</param>
  ; <param name="flags">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i SendConstBuffer(socket.i, *buf, len.i, flags.i)
    ProcedureReturn ZmqSendConstBuffer(ZeroMQWrapper::dllInstance, socket, *buf, len, flags)
  EndProcedure
  
  ; <summary>
  ; Connect
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="addr">string</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Connect(socket.i, addr.s)
    ProcedureReturn ZmqConnect(ZeroMQWrapper::dllInstance, socket, addr)
  EndProcedure
  
  ; <summary>
  ; DisConnect
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="addr">string</param>
  ; <returns>Returns integer.</returns>
  Procedure.i DisConnect(socket.i, addr.s)
    ProcedureReturn ZmqDisConnect(ZeroMQWrapper::dllInstance, socket, addr)
  EndProcedure
  
  ; <summary>
  ; Setsockopt
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="option">integer</param>
  ; <param name="optval">string</param>
  ; <param name="optvallen">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Setsockopt(socket.i, option.i, optval.s, optvallen.i)
    ProcedureReturn ZmqSetsockopt(ZeroMQWrapper::dllInstance, socket, option, optval, optvallen)
  EndProcedure
  
  ; <summary>
  ; SetsockoptPtr
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="option">integer</param>
  ; <param name="*optval">pointer</param>
  ; <param name="optvallen">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i SetsockoptPtr(socket.i, option.i, *optval, optvallen.i)
    ProcedureReturn ZmqSetsockoptPtr(ZeroMQWrapper::dllInstance, socket, option, *optval, optvallen)
  EndProcedure
  
  ; <summary>
  ; SetsockoptInt
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="option">integer</param>
  ; <param name="optval">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i SetsockoptInt(socket.i, option.i, optval.i)
    ProcedureReturn ZmqSetsockoptInt(ZeroMQWrapper::dllInstance, socket, option, optval)
  EndProcedure
  
  ; <summary>
  ; Getsockopt
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="option">integer</param>
  ; <param name="*optval">pointer</param>
  ; <param name="*optvallen">pointer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Getsockopt(socket.i, option.i, *optval, *optvallen)
    ProcedureReturn ZmqGetsockopt(ZeroMQWrapper::dllInstance, socket, option, *optval, *optvallen)
  EndProcedure
  
  ; <summary>
  ; GetsockoptInt
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="option">integer</param>
  ; <param name="*optval">pointer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i GetsockoptInt(socket.i, option.i, *optval.Long)
    ProcedureReturn ZmqGetsockoptInt(ZeroMQWrapper::dllInstance, socket, option, *optval)
  EndProcedure
  
  ; <summary>
  ; Close
  ; </summary>
  ; <param name="socket">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Close(socket.i)
    ProcedureReturn ZmqClose(ZeroMQWrapper::dllInstance, socket)
  EndProcedure
EndModule

; Module ZmqMsg
Module ZmqMsg
  ;IncludeFile "Enums.pbi"
  IncludeFile "Msg.pbi"
  
  UseModule ZeroMQWrapper
  
  ; <summary>
  ; Init
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Init(*msg.ZmqMsgT)
    ProcedureReturn ZmqMsgInit(ZeroMQWrapper::dllInstance, *msg)
  EndProcedure

  ; <summary>
  ; InitSize
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <param name="size">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i InitSize(*msg.ZmqMsgT, size.i) 
    ProcedureReturn ZmqMsgInitSize(ZeroMQWrapper::dllInstance, *msg, size)
  EndProcedure

  ; <summary>
  ; InitData
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <param name="vdata">integer</param>
  ; <param name="size">integer</param>
  ; <param name="*ffn">struct</param>
  ; <param name="hint">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i InitData(*msg.ZmqMsgT, vdata.i, size.i, *ffn.ZmqFreeFnProc, hint.i) 
    ProcedureReturn ZmqMsgInitData(ZeroMQWrapper::dllInstance, *msg, vdata, size, *ffn, hint)
  EndProcedure

  ; <summary>
  ; Send
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <param name="socket">integer</param>
  ; <param name="flags">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Send(*msg.ZmqMsgT, socket.i, flags.i) 
    ProcedureReturn ZmqMsgSend(ZeroMQWrapper::dllInstance, *msg.ZmqMsgT, socket, flags)
  EndProcedure

  ; <summary>
  ; Recv
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <param name="socket">integer</param>
  ; <param name="flags">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Recv(*msg.ZmqMsgT, socket.i, flags.i) 
    ProcedureReturn ZmqMsgRecv(ZeroMQWrapper::dllInstance, *msg.ZmqMsgT, socket, flags)
  EndProcedure

  ; <summary>
  ; Close
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Close(*msg.ZmqMsgT) 
    ProcedureReturn ZmqMsgClose(ZeroMQWrapper::dllInstance, *msg.ZmqMsgT)
  EndProcedure

  ; <summary>
  ; Move
  ; </summary>
  ; <param name="*destmsg">struct</param>
  ; <param name="*srcmsg">struct</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Move(*destmsg.ZmqMsgT, *srcmsg.ZmqMsgT) 
    ProcedureReturn ZmqMsgMove(ZeroMQWrapper::dllInstance, *destmsg, *srcmsg)
  EndProcedure

  ; <summary>
  ; Copy
  ; </summary>
  ; <param name="*destmsg">struct</param>
  ; <param name="*srcmsg">struct</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Copy(*destmsg.ZmqMsgT, *srcmsg.ZmqMsgT) 
    ProcedureReturn ZmqMsgCopy(ZeroMQWrapper::dllInstance, *destmsg, *srcmsg)
  EndProcedure

  ; <summary>
  ; ZData
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <returns>Returns integer.</returns>
  Procedure.i ZData(*msg.ZmqMsgT) 
    ProcedureReturn ZmqMsgData(ZeroMQWrapper::dllInstance, *msg)
  EndProcedure

  ; <summary>
  ; Size
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Size(*msg.ZmqMsgT) 
    ProcedureReturn ZmqMsgSize(ZeroMQWrapper::dllInstance, *msg)
  EndProcedure

  ; <summary>
  ; More
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <returns>Returns integer.</returns>
  Procedure.i More(*msg.ZmqMsgT) 
    ProcedureReturn ZmqMsgMore(ZeroMQWrapper::dllInstance, *msg)
  EndProcedure

  ; <summary>
  ; Get
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <param name="property"></param>
  ; <returns>Returns integer.</returns>
  Procedure.i Get(*msg.ZmqMsgT, property.i) 
    ProcedureReturn ZmqMsgGet(ZeroMQWrapper::dllInstance, *msg, property)
  EndProcedure
  
  ; <summary>
  ; Set
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <param name="property">integer</param>
  ; <param name="optval">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Set(*msg.ZmqMsgT, property.i, optval.i)
    ProcedureReturn ZmqMsgSet(ZeroMQWrapper::dllInstance, *msg, property, optval)
  EndProcedure
  
  ; <summary>
  ; Gets
  ; </summary>
  ; <param name="*msg">struct</param>
  ; <param name="property">string</param>
  ; <returns>Returns string.</returns>
  Procedure.s Gets(*msg.ZmqMsgT, property.s) 
    ProcedureReturn ZmqMsgGets(ZeroMQWrapper::dllInstance, *msg, property)
  EndProcedure
EndModule

; Module ZmqPoll
Module ZmqPoll
  IncludeFile "Poll.pbi"
  
  UseModule ZeroMQWrapper
  
  ; <summary>
  ; Poll
  ; </summary>
  ; <param name="*items">struct</param>
  ; <param name="nitems">integer</param>
  ; <param name="timeout">long</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Poll(*items.ZmqPollItemT, nitems.i, timeout.l)
    ProcedureReturn ZmqPoll(ZeroMQWrapper::dllInstance, *items, nitems, timeout)
  EndProcedure
EndModule

; Module ZmqProxy
Module ZmqProxy
  IncludeFile "Proxy.pbi"
  
  UseModule ZeroMQWrapper
  
  ; <summary>
  ; Proxy
  ; </summary>
  ; <param name="frontend">integer</param>
  ; <param name="backend">integer</param>
  ; <param name="capture">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Proxy(frontend.i, backend.i, capture.i)
    ProcedureReturn ZmqProxy(ZeroMQWrapper::dllInstance, frontend, backend, capture)
  EndProcedure
  
  ; <summary>
  ; Steerable
  ; </summary>
  ; <param name="frontend">integer</param>
  ; <param name="backend">integer</param>
  ; <param name="capture">integer</param>
  ; <param name="control">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Steerable(frontend.i, backend.i, capture.i, control.i)
    ProcedureReturn ZmqProxySteerable(ZeroMQWrapper::dllInstance, frontend, backend, capture, control)
  EndProcedure
EndModule

; Module ZmqSecurity
Module ZmqSecurity
  IncludeFile "Security.pbi"
  
  UseModule ZeroMQWrapper
  
  ; <summary>
  ; Z85Encode
  ; </summary>
  ; <param name="*dest">pointer</param>
  ; <param name="*data">pointer</param>
  ; <param name="size">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Z85Encode(*dest, *data, size.i)
    ProcedureReturn ZmqZ85Encode(ZeroMQWrapper::dllInstance, *dest, *data, size)
  EndProcedure
  
  ; <summary>
  ; Z85Decode
  ; </summary>
  ; <param name="*dest">pointer</param>
  ; <param name="string">string</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Z85Decode(*dest, string.s)
    ProcedureReturn ZmqZ85Decode(ZeroMQWrapper::dllInstance, *dest, string)
  EndProcedure
  
  ; <summary>
  ; Z85EncodeStr
  ; </summary>
  ; <param name="*data">pointer</param>
  ; <param name="size">integer</param>
  ; <returns>Returns string.</returns>
  Procedure.s Z85EncodeStr(*data, size.i)
    ProcedureReturn ZmqZ85EncodeStr(ZeroMQWrapper::dllInstance, *data, size)
  EndProcedure
  
  ; <summary>
  ; Z85DecodeStr
  ; </summary>
  ; <param name="string">string</param>
  ; <param name="*dest">pointer</param>
  ; <param name="destSize">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Z85DecodeStr(string.s, *dest, destSize.i)
    ProcedureReturn ZmqZ85DecodeStr(ZeroMQWrapper::dllInstance, string, *dest, destSize)
  EndProcedure
  
  ; <summary>
  ; CurveKeypair
  ; </summary>
  ; <param name="*z85Public">pointer</param>
  ; <param name="*z85Secret">pointer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i CurveKeypair(*z85Public, *z85Secret)
    ProcedureReturn ZmqCurveKeypair(ZeroMQWrapper::dllInstance, *z85Public, *z85Secret)
  EndProcedure
  
  ; <summary>
  ; CurvePublic
  ; </summary>
  ; <param name="*z85Public">pointer</param>
  ; <param name="z85Secret">string</param>
  ; <returns>Returns integer.</returns>
  Procedure.i CurvePublic(*z85Public, z85Secret.s)
    ProcedureReturn ZmqCurvePublic(ZeroMQWrapper::dllInstance, *z85Public, z85Secret)
  EndProcedure
  
  ; <summary>
  ; CurvePublicStr
  ; </summary>
  ; <param name="z85Secret">string</param>
  ; <returns>Returns string.</returns>
  Procedure.s CurvePublicStr(z85Secret.s)
    ProcedureReturn ZmqCurvePublicStr(ZeroMQWrapper::dllInstance, z85Secret)
  EndProcedure
EndModule

; Module ZmqFrames
Module ZmqFrames
  IncludeFile "Frames.pbi"
  
  UseModule ZeroMQWrapper
  
  ; <summary>
  ; FramesFree
  ; </summary>
  ; <param name="*frames">pointer to ZmqFrameT array</param>
  ; <param name="frameCount">integer</param>
  ; <returns>Returns void.</returns>
  Procedure FramesFree(*frames.ZmqFrameT, frameCount.i)
    ZmqFramesFree(*frames, frameCount)
  EndProcedure
  
  ; <summary>
  ; HasRcvMore
  ; </summary>
  ; <param name="socket">integer</param>
  ; <returns>Returns 1 if more frames follow, otherwise 0.</returns>
  Procedure.i HasRcvMore(socket.i)
    ProcedureReturn ZmqHasRcvMore(ZeroMQWrapper::dllInstance, socket)
  EndProcedure
  
  ; <summary>
  ; FrameToStr
  ; </summary>
  ; <param name="*frame">pointer</param>
  ; <returns>Returns UTF-8 string for the frame bytes.</returns>
  Procedure.s FrameToStr(*frame.ZmqFrameT)
    ProcedureReturn ZmqFrameToStr(*frame)
  EndProcedure
  
  ; <summary>
  ; SendFrames
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="*frames">pointer to ZmqFrameT array</param>
  ; <param name="frameCount">integer</param>
  ; <returns>Returns 0 on success, -1 on failure.</returns>
  Procedure.i SendFrames(socket.i, *frames.ZmqFrameT, frameCount.i)
    ProcedureReturn ZmqSendFrames(ZeroMQWrapper::dllInstance, socket, *frames, frameCount)
  EndProcedure
  
  ; <summary>
  ; SendStrings
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="Array texts.s(1)">string array</param>
  ; <param name="count">integer</param>
  ; <returns>Returns 0 on success, -1 on failure.</returns>
  Procedure.i SendStrings(socket.i, Array texts.s(1), count.i)
    ProcedureReturn ZmqSendStrings(ZeroMQWrapper::dllInstance, socket, texts(), count)
  EndProcedure
  
  ; <summary>
  ; RecvAllFrames
  ; </summary>
  ; <param name="socket">integer</param>
  ; <param name="*pFrames">address of pointer that receives ZmqFrameT array</param>
  ; <param name="*frameCount">receives frame count</param>
  ; <param name="maxFrames">integer</param>
  ; <returns>Returns frame count on success, -1 on failure.</returns>
  Procedure.i RecvAllFrames(socket.i, *pFrames, *frameCount.Integer, maxFrames.i = #ZMQ_FRAMES_MAX_DFLT)
    ProcedureReturn ZmqRecvAllFrames(ZeroMQWrapper::dllInstance, socket, *pFrames, *frameCount, maxFrames)
  EndProcedure
EndModule

; Module ZmqHelper
Module ZmqHelper
  IncludeFile "Helper.pbi"
  
  UseModule ZeroMQWrapper
  
  ; <summary>
  ; StopwatchStart
  ; </summary>
  ; <returns>Returns integer.</returns>
  Procedure.i StopwatchStart()
    ProcedureReturn ZmqStopwatchStart(ZeroMQWrapper::dllInstance)
  EndProcedure
  
  ; <summary>
  ; StopwatchIntermediate
  ; </summary>
  ; <param name="watch_">integer</param>
  ; <returns>Returns long.</returns>
  Procedure.l StopwatchIntermediate(watch_.i)
    ProcedureReturn ZmqStopwatchIntermediate(ZeroMQWrapper::dllInstance, watch_)
  EndProcedure
  
  ; <summary>
  ; StopwatchStop
  ; </summary>
  ; <param name="watch_">integer</param>
  ; <returns>Returns long.</returns>
  Procedure.l StopwatchStop(watch_.i)
    ProcedureReturn ZmqStopwatchStop(ZeroMQWrapper::dllInstance, watch_)
  EndProcedure
  
  ; <summary>
  ; Sleep
  ; </summary>
  ; <param name="seconds_">integer</param>
  ; <returns>Returns void.</returns>
  Procedure Sleep(seconds_.i)
    ZmqSleep(ZeroMQWrapper::dllInstance, seconds_)
  EndProcedure
  
  ; <summary>
  ; Threadstart
  ; </summary>
  ; <param name="*func_">struct</param>
  ; <param name="arg_">integer</param>
  ; <returns>Returns integer.</returns>
  Procedure.i Threadstart(*func_.ZmqThreadFnProc, arg_.i)
    ProcedureReturn ZmqThreadstart(ZeroMQWrapper::dllInstance, *func_, arg_)
  EndProcedure 
  
  ; <summary>
  ; Threadclose
  ; </summary>
  ; <param name="thread_">integer</param>
  ; <returns>Returns void.</returns>
  Procedure Threadclose(thread_.i)
    ZmqThreadclose(ZeroMQWrapper::dllInstance, thread_)
  EndProcedure
EndModule  
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 20
; FirstLine = 12
; Folding = ----------
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0