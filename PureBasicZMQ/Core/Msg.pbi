;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Zmq Function Declare

; <summary>
; ZmqMsgInit
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgInit(dllInstance.i, *msg.ZmqMsgT)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgInit
    lResult = ZmqApiCache::Table\MsgInit(*msg)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgInitSize
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <param name="size">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgInitSize(dllInstance.i, *msg.ZmqMsgT, size.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgInitSize
    lResult = ZmqApiCache::Table\MsgInitSize(*msg, size)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgInitData
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <param name="vdata">integer</param>
; <param name="size">integer</param>
; <param name="*ffn">struct</param>
; <param name="hint">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgInitData(dllInstance.i, *msg.ZmqMsgT, vdata.i, size.i, *ffn.ZmqFreeFnProc, hint.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgInitData
    lResult = ZmqApiCache::Table\MsgInitData(*msg, vdata, size, *ffn, hint)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgSend
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <param name="socket">integer</param>
; <param name="flags">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgSend(dllInstance.i, *msg.ZmqMsgT, socket.i, flags.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgSend
    lResult = ZmqApiCache::Table\MsgSend(*msg, socket, flags)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgRecv
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <param name="socket">integer</param>
; <param name="flags">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgRecv(dllInstance.i, *msg.ZmqMsgT, socket.i, flags.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgRecv
    lResult = ZmqApiCache::Table\MsgRecv(*msg, socket, flags)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgClose
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgClose(dllInstance.i, *msg.ZmqMsgT)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgClose
    lResult = ZmqApiCache::Table\MsgClose(*msg)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgMove
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*destmsg">struct</param>
; <param name="*srcmsg">struct</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgMove(dllInstance.i, *destmsg.ZmqMsgT, *srcmsg.ZmqMsgT)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgMove
    lResult = ZmqApiCache::Table\MsgMove(*destmsg, *srcmsg)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgCopy
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*destmsg">struct</param>
; <param name="*srcmsg">struct</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgCopy(dllInstance.i, *destmsg.ZmqMsgT, *srcmsg.ZmqMsgT)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgCopy
    lResult = ZmqApiCache::Table\MsgCopy(*destmsg, *srcmsg)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgData
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgData(dllInstance.i, *msg.ZmqMsgT)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgData
    lResult = ZmqApiCache::Table\MsgData(*msg)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgSize
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgSize(dllInstance.i, *msg.ZmqMsgT)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgSize
    lResult = ZmqApiCache::Table\MsgSize(*msg)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgMore
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgMore(dllInstance.i, *msg.ZmqMsgT)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgMore
    lResult = ZmqApiCache::Table\MsgMore(*msg)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgGet
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <param name="property">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgGet(dllInstance.i, *msg.ZmqMsgT, property.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgGet
    lResult = ZmqApiCache::Table\MsgGet(*msg, property)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgSet
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <param name="property">integer</param>
; <param name="optval">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqMsgSet(dllInstance.i, *msg.ZmqMsgT, property.i, optval.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgSet
    lResult = ZmqApiCache::Table\MsgSet(*msg, property, optval)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqMsgGets
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*msg">struct</param>
; <param name="property">string</param>
; <returns>Returns string.</returns>
Procedure.s ZmqMsgGets(dllInstance.i, *msg.ZmqMsgT, property.s)
  Protected.s lResult
  Protected.i lResultAddress
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\MsgGets
    lResultAddress = ZmqApiCache::Table\MsgGets(*msg, property)
    
    If lResultAddress > 0
      lResult = PeekS(lResultAddress, -1, #PB_UTF8)
    EndIf
  EndIf
  
  ProcedureReturn lResult
EndProcedure
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 19
; Folding = ---
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0
