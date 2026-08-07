;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Socket
    lResult = ZmqApiCache::Table\Socket(s, type)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\SocketMonitor
    lResult = ZmqApiCache::Table\SocketMonitor(socket, addr, events)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Bind
    lResult = ZmqApiCache::Table\Bind(socket, addr)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\UnBind
    lResult = ZmqApiCache::Table\UnBind(socket, addr)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Recv
    lResult = ZmqApiCache::Table\Recv(socket, *buf, len, flags)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Send
    lResult = ZmqApiCache::Table\Send(socket, buf, len, flags)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\SendConst
    lResult = ZmqApiCache::Table\SendConst(socket, buf, len, flags)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\SendBuffer
    lResult = ZmqApiCache::Table\SendBuffer(socket, *buf, len, flags)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\SendConstBuffer
    lResult = ZmqApiCache::Table\SendConstBuffer(socket, *buf, len, flags)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Connect
    lResult = ZmqApiCache::Table\Connect(socket, addr)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\DisConnect
    lResult = ZmqApiCache::Table\DisConnect(socket, addr)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Setsockopt
    lResult = ZmqApiCache::Table\Setsockopt(socket, option, optval, optvallen)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\SetsockoptPtr
    lResult = ZmqApiCache::Table\SetsockoptPtr(socket, option, *optval, optvallen)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Getsockopt
    lResult = ZmqApiCache::Table\Getsockopt(socket, option, *optval, *optvallen)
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
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Close
    lResult = ZmqApiCache::Table\Close(socket)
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
