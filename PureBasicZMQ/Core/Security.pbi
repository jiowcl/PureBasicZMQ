;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Zmq Function Declare

; <summary>
; ZmqZ85Encode
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*dest">pointer</param>
; <param name="*data">pointer</param>
; <param name="size">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqZ85Encode(dllInstance.i, *dest, *data, size.i)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Z85Encode
    lResult = ZmqApiCache::Table\Z85Encode(*dest, *data, size)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqZ85Decode
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*dest">pointer</param>
; <param name="string">string</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqZ85Decode(dllInstance.i, *dest, string.s)
  Protected.i lResult
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\Z85Decode
    lResult = ZmqApiCache::Table\Z85Decode(*dest, string)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqZ85EncodeStr
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*data">pointer</param>
; <param name="size">integer</param>
; <returns>Returns string.</returns>
Procedure.s ZmqZ85EncodeStr(dllInstance.i, *data, size.i)
  Protected.s lResult
  Protected.i destSize
  Protected *dest
  
  If size <= 0 Or (size % 4) <> 0
    ProcedureReturn ""
  EndIf
  
  destSize = ((size * 5) / 4) + 1
  *dest = AllocateMemory(destSize)
  
  If *dest
    If ZmqZ85Encode(dllInstance, *dest, *data, size)
      lResult = PeekS(*dest, -1, #PB_Ascii)
    EndIf
    
    FreeMemory(*dest)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqZ85DecodeStr
; </summary>
; <param name="dllInstance">integer</param>
; <param name="string">string</param>
; <param name="*dest">pointer</param>
; <param name="destSize">integer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqZ85DecodeStr(dllInstance.i, string.s, *dest, destSize.i)
  Protected.i needSize
  
  needSize = (Len(string) * 4) / 5
  
  If needSize <= 0 Or destSize < needSize Or *dest = 0
    ProcedureReturn 0
  EndIf
  
  ProcedureReturn ZmqZ85Decode(dllInstance, *dest, string)
EndProcedure

; <summary>
; ZmqCurveKeypair
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*z85Public">pointer</param>
; <param name="*z85Secret">pointer</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqCurveKeypair(dllInstance.i, *z85Public, *z85Secret)
  Protected.i lResult = -1
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\CurveKeypair
    lResult = ZmqApiCache::Table\CurveKeypair(*z85Public, *z85Secret)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqCurvePublic
; </summary>
; <param name="dllInstance">integer</param>
; <param name="*z85Public">pointer</param>
; <param name="z85Secret">string</param>
; <returns>Returns integer.</returns>
Procedure.i ZmqCurvePublic(dllInstance.i, *z85Public, z85Secret.s)
  Protected.i lResult = -1
  
  If IsLibrary(dllInstance) And ZmqApiCache::Table\CurvePublic
    lResult = ZmqApiCache::Table\CurvePublic(*z85Public, z85Secret)
  EndIf
  
  ProcedureReturn lResult
EndProcedure

; <summary>
; ZmqCurvePublicStr
; </summary>
; <param name="dllInstance">integer</param>
; <param name="z85Secret">string</param>
; <returns>Returns string.</returns>
Procedure.s ZmqCurvePublicStr(dllInstance.i, z85Secret.s)
  Protected.s lResult
  Protected *z85Public
  
  *z85Public = AllocateMemory(#ZMQ_CURVE_KEYSIZE_Z85 + 1)
  
  If *z85Public
    If ZmqCurvePublic(dllInstance, *z85Public, z85Secret) = 0
      lResult = PeekS(*z85Public, -1, #PB_Ascii)
    EndIf
    
    FreeMemory(*z85Public)
  EndIf
  
  ProcedureReturn lResult
EndProcedure
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 5
; Folding = -
; EnableXP
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField4 = 1.0.0
