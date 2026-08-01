;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Prototype Function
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

; Zmq Function Declare

; <summary>
; ZmqSocket
; </summary>
; <param name="dllInstance">integer</param>
; <param name="s">integer</param>
; <param name="type">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSocket(dllInstance.i, s.i, type.i)
  Protected.i lResult
  Protected.ZmqSocketFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_socket")
    
    If pFuncCall > 0
      lResult = pFuncCall(s, type)
    EndIf
  EndIf
    
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSocketMonitor
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="addr">string</param>
; <param name="events">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSocketMonitor(dllInstance.i, socket.i, addr.s, events.i)
  Protected.i lResult
  Protected.ZmqSocketMonitorFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_socket_monitor")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, addr, events)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqBind
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="addr">string</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqBind(dllInstance.i, socket.i, addr.s)
  Protected.i lResult
  Protected.ZmqBindFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_bind")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, addr)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqUnBind
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="addr">string</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqUnBind(dllInstance.i, socket.i, addr.s)
  Protected.i lResult
  Protected.ZmqBindFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_unbind")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, addr)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqRecv
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="*buf">pointer</param>
; <param name="len">integer</param>
; <param name="flags">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqRecv(dllInstance.i, socket.i, *buf, len.i, flags.i)
  Protected.i lResult
  Protected.ZmqRecvFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_recv")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, *buf, len, flags)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSend
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="buf">string</param>
; <param name="len">integer</param>
; <param name="flags">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSend(dllInstance.i, socket.i, buf.s, len.i, flags.i)
  Protected.i lResult
  Protected.ZmqSendFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_send")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, buf, len, flags)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSendConst
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="buf">string</param>
; <param name="len">integer</param>
; <param name="flags">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSendConst(dllInstance.i, socket.i, buf.s, len.i, flags.i)
  Protected.i lResult
  Protected.ZmqSendConstFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_send_const")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, buf, len, flags)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSendBuffer
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="*buf">pointer</param>
; <param name="len">integer</param>
; <param name="flags">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSendBuffer(dllInstance.i, socket.i, *buf, len.i, flags.i)
  Protected.i lResult
  Protected.ZmqSendBufferFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_send")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, *buf, len, flags)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSendConstBuffer
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="*buf">pointer</param>
; <param name="len">integer</param>
; <param name="flags">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSendConstBuffer(dllInstance.i, socket.i, *buf, len.i, flags.i)
  Protected.i lResult
  Protected.ZmqSendConstBufferFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_send_const")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, *buf, len, flags)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqConnect
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="addr">string</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqConnect(dllInstance.i, socket.i, addr.s)
  Protected.i lResult
  Protected.ZmqConnectFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_connect")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, addr)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqDisConnect
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="addr">string</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqDisConnect(dllInstance.i, socket.i, addr.s)
  Protected.i lResult
  Protected.ZmqDisConnectFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_disconnect")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, addr)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSetsockopt
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="option">integer</param>
; <param name="optval">string</param>
; <param name="optvallen">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSetsockopt(dllInstance.i, socket.i, option.i, optval.s, optvallen.i)
  Protected.i lResult
  Protected.ZmqSetsockoptFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_setsockopt")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, option, optval, optvallen)
    EndIf
  EndIf  
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSetsockoptPtr
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="option">integer</param>
; <param name="*optval">pointer</param>
; <param name="optvallen">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSetsockoptPtr(dllInstance.i, socket.i, option.i, *optval, optvallen.i)
  Protected.i lResult
  Protected.ZmqSetsockoptPtrFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_setsockopt")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, option, *optval, optvallen)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqSetsockoptInt
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="option">integer</param>
; <param name="optval">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqSetsockoptInt(dllInstance.i, socket.i, option.i, optval.i)
  Protected.l value = optval
  
  ProcedureReturn ZmqSetsockoptPtr(dllInstance, socket, option, @value, 4)
EndProcedure

; <summary>
; ZmqGetsockopt
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="option">integer</param>
; <param name="*optval">pointer</param>
; <param name="*optvallen">pointer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqGetsockopt(dllInstance.i, socket.i, option.i, *optval, *optvallen)
  Protected.i lResult
  Protected.ZmqGetsockoptFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_getsockopt")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket, option, *optval, *optvallen)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqGetsockoptInt
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <param name="option">integer</param>
; <param name="*optval">pointer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqGetsockoptInt(dllInstance.i, socket.i, option.i, *optval.Long)
  Protected.l value = 0
  Protected.i optvallen = 4
  Protected.i lResult
  
  lResult = ZmqGetsockopt(dllInstance, socket, option, @value, @optvallen)
  
  If lResult = 0 And *optval
    *optval\l = value
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqClose
; </summary>
; <param name="dllInstance">integer</param>
; <param name="socket">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqClose(dllInstance.i, socket.i)
  Protected.i lResult
  Protected.ZmqCloseFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_close")
    
    If pFuncCall > 0
      lResult = pFuncCall(socket)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 59
; FirstLine = 18
; Folding = ---
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0