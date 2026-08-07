;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Prototype Function
PrototypeC.i ZmqErrnoFunc()
PrototypeC.i ZmqStrerrorFunc(errnum.i)
PrototypeC ZmqVersionFunc(*major.Integer, *minor.Integer, *patch.Integer)
PrototypeC.i ZmqHasFunc(capability.p-Ascii)

PrototypeC.i ZmqCtxNewFunc()
PrototypeC.i ZmqCtxTermFunc(context.i)
PrototypeC.i ZmqCtxShutdownFunc(context.i)
PrototypeC.i ZmqCtxSetFunc(context.i, option.i, optval.i)
PrototypeC.i ZmqCtxGetFunc(context.i, option.i)

PrototypeC.i ZmqSocketFunc(s.i, type.i)
PrototypeC.i ZmqSocketMonitorFunc(socket.i, addr.p-Ascii, events.i)
PrototypeC.i ZmqBindFunc(socket.i, addr.p-Ascii)
PrototypeC.i ZmqUnBindFunc(socket.i, addr.p-Ascii)
PrototypeC.i ZmqRecvFunc(socket.i, *buf, len.i, flags.i)
PrototypeC.i ZmqSendFunc(socket.i, buf.p-Ascii, leng.i, flags.i)
PrototypeC.i ZmqSendConstFunc(socket.i, buf.p-Ascii, leng.i, flags.i)
PrototypeC.i ZmqSendBufferFunc(socket.i, *buf, leng.i, flags.i)
PrototypeC.i ZmqSendConstBufferFunc(socket.i, *buf, leng.i, flags.i)
PrototypeC.i ZmqConnectFunc(socket.i, addr.p-Ascii)
PrototypeC.i ZmqDisConnectFunc(socket.i, addr.p-Ascii)
PrototypeC.i ZmqSetsockoptFunc(socket.i, option.i, optval.p-Ascii, optvallen.i)
PrototypeC.i ZmqSetsockoptPtrFunc(socket.i, option.i, *optval, optvallen.i)
PrototypeC.i ZmqGetsockoptFunc(socket.i, option.i, *optval, *optvallen)
PrototypeC.i ZmqCloseFunc(socket.i)

PrototypeC.i ZmqMsgInitFunc(*msg.ZmqMsgT)
PrototypeC.i ZmqMsgInitSizeFunc(*msg.ZmqMsgT, size.i)
PrototypeC.i ZmqMsgInitDataFunc(*msg.ZmqMsgT, vData.i, size.i, *ffn.ZmqFreeFnProc, hint.i)
PrototypeC.i ZmqMsgSendFunc(*msg.ZmqMsgT, socket.i, flags.i)
PrototypeC.i ZmqMsgRecvFunc(*msg.ZmqMsgT, socket.i, flags.i)
PrototypeC.i ZmqMsgCloseFunc(*msg.ZmqMsgT)
PrototypeC.i ZmqMsgMoveFunc(*destmsg.ZmqMsgT, *srcmsg.ZmqMsgT)
PrototypeC.i ZmqMsgCopyFunc(*destmsg.ZmqMsgT, *srcmsg.ZmqMsgT)
PrototypeC.i ZmqMsgDataFunc(*msg.ZmqMsgT)
PrototypeC.i ZmqMsgSizeFunc(*msg.ZmqMsgT)
PrototypeC.i ZmqMsgMoreFunc(*msg.ZmqMsgT)
PrototypeC.i ZmqMsgGetFunc(*msg.ZmqMsgT, property.i)
PrototypeC.i ZmqMsgSetFunc(*msg.ZmqMsgT, property.i, optval.i)
PrototypeC.i ZmqMsgGetsFunc(*msg.ZmqMsgT, property.p-Ascii)

PrototypeC.i ZmqPollFunc(*items.ZmqPollItemT, nitems.i, timeout.l)

PrototypeC.i ZmqProxyFunc(frontend.i, backend.i, capture.i)
PrototypeC.i ZmqProxySteerableFunc(frontend.i, backend.i, capture.i, control.i)

PrototypeC.i ZmqZ85EncodeFunc(*dest, *data, size.i)
PrototypeC.i ZmqZ85DecodeFunc(*dest, string.p-Ascii)
PrototypeC.i ZmqCurveKeypairFunc(*z85Public, *z85Secret)
PrototypeC.i ZmqCurvePublicFunc(*z85Public, z85Secret.p-Ascii)

PrototypeC.i ZmqStopwatchStartFunc()
PrototypeC.l ZmqStopwatchIntermediateFunc(watch.i)
PrototypeC.l ZmqStopwatchStopFunc(watch.i)
PrototypeC ZmqSleepFunc(seconds_.i)
PrototypeC.i ZmqThreadstartFunc(*func.ZmqThreadFnProc, arg.i)
PrototypeC ZmqThreadcloseFunc(thread.i)

; Resolved Export Table
Structure ZmqApiT
  Errno.ZmqErrnoFunc
  Strerror.ZmqStrerrorFunc
  Version.ZmqVersionFunc
  Has.ZmqHasFunc
  
  CtxNew.ZmqCtxNewFunc
  CtxTerm.ZmqCtxTermFunc
  CtxShutdown.ZmqCtxShutdownFunc
  CtxSet.ZmqCtxSetFunc
  CtxGet.ZmqCtxGetFunc
  
  Socket.ZmqSocketFunc
  SocketMonitor.ZmqSocketMonitorFunc
  Bind.ZmqBindFunc
  UnBind.ZmqUnBindFunc
  Recv.ZmqRecvFunc
  Send.ZmqSendFunc
  SendConst.ZmqSendConstFunc
  SendBuffer.ZmqSendBufferFunc
  SendConstBuffer.ZmqSendConstBufferFunc
  Connect.ZmqConnectFunc
  DisConnect.ZmqDisConnectFunc
  Setsockopt.ZmqSetsockoptFunc
  SetsockoptPtr.ZmqSetsockoptPtrFunc
  Getsockopt.ZmqGetsockoptFunc
  Close.ZmqCloseFunc
  
  MsgInit.ZmqMsgInitFunc
  MsgInitSize.ZmqMsgInitSizeFunc
  MsgInitData.ZmqMsgInitDataFunc
  MsgSend.ZmqMsgSendFunc
  MsgRecv.ZmqMsgRecvFunc
  MsgClose.ZmqMsgCloseFunc
  MsgMove.ZmqMsgMoveFunc
  MsgCopy.ZmqMsgCopyFunc
  MsgData.ZmqMsgDataFunc
  MsgSize.ZmqMsgSizeFunc
  MsgMore.ZmqMsgMoreFunc
  MsgGet.ZmqMsgGetFunc
  MsgSet.ZmqMsgSetFunc
  MsgGets.ZmqMsgGetsFunc
  
  Poll.ZmqPollFunc
  
  Proxy.ZmqProxyFunc
  ProxySteerable.ZmqProxySteerableFunc
  
  Z85Encode.ZmqZ85EncodeFunc
  Z85Decode.ZmqZ85DecodeFunc
  CurveKeypair.ZmqCurveKeypairFunc
  CurvePublic.ZmqCurvePublicFunc
  
  StopwatchStart.ZmqStopwatchStartFunc
  StopwatchIntermediate.ZmqStopwatchIntermediateFunc
  StopwatchStop.ZmqStopwatchStopFunc
  Sleep.ZmqSleepFunc
  Threadstart.ZmqThreadstartFunc
  Threadclose.ZmqThreadcloseFunc
EndStructure
