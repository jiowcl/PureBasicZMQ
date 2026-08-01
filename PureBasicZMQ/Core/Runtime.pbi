;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Prototype Function
PrototypeC.i ZmqErrnoFunc()
PrototypeC.i ZmqStrerrorFunc(errnum.i)
PrototypeC ZmqVersionFunc(*major.Integer, *minor.Integer, *patch.Integer)
PrototypeC.i ZmqHasFunc(capability.p-Ascii)

; Zmq Function Declare

; <summary>
; ZmqErrno
; </summary>
; <param name="dllInstance">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqErrno(dllInstance.i)
  Protected.i lResult
  Protected.ZmqErrnoFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_errno")
    
    If pFuncCall > 0
      lResult = pFuncCall()
    EndIf  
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
  Protected.ZmqStrerrorFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_strerror")
    
    If pFuncCall > 0
      lResult = PeekS(pFuncCall(errnum), -1, #PB_UTF8)
    EndIf  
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
  Protected.ZmqVersionFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_version")
    
    If pFuncCall > 0
      pFuncCall(*major, *minor, *patch)
    EndIf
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
  Protected.ZmqHasFunc pFuncCall
  
  If IsLibrary(dllInstance)
    pFuncCall = GetFunction(dllInstance, "zmq_has")
    
    If pFuncCall > 0
      lResult = pFuncCall(capability)
    EndIf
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