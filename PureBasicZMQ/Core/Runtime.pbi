;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Zmq Function Declare

; <summary>
; ZmqErrno
; </summary>
; <param name="dllInstance">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqErrno(dllInstance.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Errno
    lResult = ZmqApiCache::Table\Errno()
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqStrerror
; </summary>
; <param name="dllInstance">integer</param>
; <param name="errnum">integer</param>
; <returns>Returns string.</returns>
Procedure.s ZmqStrerror(dllInstance.i, errnum.i)
  Protected.s lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Strerror
    lResult = PeekS(ZmqApiCache::Table\Strerror(errnum), -1, #PB_UTF8)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqVersion
; </summary>
; <param name="dllInstance">integer</param>
; <param name="major">pointer</param>
; <param name="minor">pointer</param>
; <param name="patch">pointer</param>
; <returns>Returns void.</returns>
Procedure ZmqVersion(dllInstance.i, *major.Integer, *minor.Integer, *patch.Integer)
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Version
    ZmqApiCache::Table\Version(*major, *minor, *patch)
  EndIf
EndProcedure

; <summary>
; ZmqHas
; </summary>
; <param name="dllInstance">integer</param>
; <param name="capability">string</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqHas(dllInstance.i, capability.s)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Has
    lResult = ZmqApiCache::Table\Has(capability)
  EndIf
  
  ProcedureReturn lResult
EndProcedure
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 24
; Folding = -
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0
