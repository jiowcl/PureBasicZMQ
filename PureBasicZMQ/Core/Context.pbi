;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Zmq Function Declare

; <summary>
; ZmqCtxNew
; </summary>
; <param name="dllInstance">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqCtxNew(dllInstance.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\CtxNew
    lResult = ZmqApiCache::Table\CtxNew()
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqCtxTerm
; </summary>
; <param name="dllInstance">integer</param>
; <param name="context">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqCtxTerm(dllInstance.i, context.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\CtxTerm
    lResult = ZmqApiCache::Table\CtxTerm(context)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqCtxShutdown
; </summary>
; <param name="dllInstance">integer</param>
; <param name="context">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqCtxShutdown(dllInstance.i, context.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\CtxShutdown
    lResult = ZmqApiCache::Table\CtxShutdown(context)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqCtxSet
; </summary>
; <param name="dllInstance">integer</param>
; <param name="context">integer</param>
; <param name="option">integer</param>
; <param name="optval">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqCtxSet(dllInstance.i, context.i, option.i, optval.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\CtxSet
    lResult = ZmqApiCache::Table\CtxSet(context, option, optval)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqCtxGet
; </summary>
; <param name="dllInstance">integer</param>
; <param name="context">integer</param>
; <param name="option">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqCtxGet(dllInstance.i, context.i, option.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\CtxGet
    lResult = ZmqApiCache::Table\CtxGet(context, option)
  EndIf
  
  ProcedureReturn lResult
EndProcedure
; IDE Options = PureBasic 5.72 (Windows - x86)
; CursorPosition = 25
; Folding = -
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0
