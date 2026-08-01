;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

EnableExplicit

IncludeFile "../Core/ZeroMQ.pbi"

Global lpszCurrentDir.s = GetCurrentDirectory()

; Libzmq version (x86/x64)
CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
  Global lpszLibZmqDir.s = "Library/x64"
  Global lpszLibZmqDll.s = lpszCurrentDir + lpszLibZmqDir + "/libzmq.dll"
  
  SetCurrentDirectory(lpszCurrentDir + lpszLibZmqDir)
CompilerElse
  Global lpszLibZmqDir.s = "Library/x86"
  Global lpszLibZmqDll.s = lpszCurrentDir + lpszLibZmqDir + "/libzmq.dll"  
  
  SetCurrentDirectory(lpszCurrentDir + lpszLibZmqDir)
CompilerEndIf

Global hLibrary.i = ZmqDllOpen(lpszLibZmqDll)

Global Frontend.i
Global Backend.i
Global Control.i

ProcedureC TestZmqProxyProc(vData.i)
  PrintN("Proxy started")
  ZmqProxySteerable(hLibrary, Frontend, Backend, 0, Control)
  PrintN("Proxy stopped")
EndProcedure

If hLibrary
  OpenConsole()
  
  Define Context.i = ZmqCtxNew(hLibrary)
  
  Frontend = ZmqSocket(hLibrary, Context, #ZMQ_ROUTER)
  Backend = ZmqSocket(hLibrary, Context, #ZMQ_DEALER)
  Control = ZmqSocket(hLibrary, Context, #ZMQ_PAIR)
  Define ControlPeer.i = ZmqSocket(hLibrary, Context, #ZMQ_PAIR)
  
  ZmqSetsockoptInt(hLibrary, Frontend, #ZMQ_LINGER, 0)
  ZmqSetsockoptInt(hLibrary, Backend, #ZMQ_LINGER, 0)
  ZmqSetsockoptInt(hLibrary, Control, #ZMQ_LINGER, 0)
  ZmqSetsockoptInt(hLibrary, ControlPeer, #ZMQ_LINGER, 0)
  
  ZmqBind(hLibrary, Frontend, "tcp://*:1710")
  ZmqBind(hLibrary, Backend, "tcp://*:1711")
  ZmqBind(hLibrary, Control, "inproc://proxy-control")
  ZmqConnect(hLibrary, ControlPeer, "inproc://proxy-control")
  
  PrintN("Frontend: tcp://*:1710")
  PrintN("Backend: tcp://*:1711")
  
  Define threadProxy.i = ZmqThreadstart(hLibrary, @TestZmqProxyProc(), 0)
  
  Delay(500)
  
  Define lpszTerminate.s = "TERMINATE"
  ZmqSend(hLibrary, ControlPeer, lpszTerminate, Len(lpszTerminate), 0)
  
  Delay(200)
  ZmqThreadclose(hLibrary, threadProxy)
  
  ZmqClose(hLibrary, ControlPeer)
  ZmqClose(hLibrary, Control)
  ZmqClose(hLibrary, Backend)
  ZmqClose(hLibrary, Frontend)
  ZmqCtxShutdown(hLibrary, Context)
  
  Input()
  CloseConsole()
  
  ZmqDllClose(hLibrary)
EndIf
; IDE Options = PureBasic 5.72 (Windows - x64)
; CursorPosition = 11
; Folding = -
; EnableXP
; Executable = ..\Proxy.exe
; CurrentDirectory = ../
; IncludeVersionInfo
; VersionField2 = Inwazy Technology
; VersionField3 = PureBasicZMQ
; VersionField9 = Ji-Feng Tsai
; VersionField13 = jiowcl@gmail.com
