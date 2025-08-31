module Prim 
import ElabTests
import Language.Reflection
%language ElabReflection

-- Because I am lazy, a large part of this file was auto generated
public export
||| Primitive Monad for LLVM C bindings.
PM : Type -> Type 
PM = PrimIO
public export
||| `void*`
CPtr : Type 
CPtr = AnyPtr
public export
||| A C FFI List 
CList : Type -> Type 
CList a = Ptr a
public export
||| `unsigned`
CUnsigned : Type 
CUnsigned = Bits32

public export
CEnum : Type 
CEnum = Bits32

public export
CUInt64 : Type 
CUInt64 = Bits64
public export
CULongLong : Type 
CULongLong = Bits64 -- TODO: Check this
public export
LLVMContext : Type 
LLVMContext = CPtr
public export
LLVMType : Type 
LLVMType = CPtr 
public export
LLVMValue : Type
LLVMValue = CPtr
public export
LLVMBool : Type 
LLVMBool = Int -- Not sure who thought of this, but apparently bool is a Int
public export
-- Additional useful type aliases and constants
LLVMBuilder : Type
LLVMBuilder = CPtr
public export
LLVMModule : Type 
LLVMModule = CPtr
public export
LLVMBasicBlock : Type
LLVMBasicBlock = CPtr
public export
LLVMInstruction : Type
LLVMInstruction = CPtr
public export
LLVMGenericValue : Type
LLVMGenericValue = CPtr
public export
LLVMExecutionEngine : Type
LLVMExecutionEngine = CPtr
public export
LLVMPassManager : Type
LLVMPassManager = CPtr
public export
LLVMTargetData : Type
LLVMTargetData = CPtr
public export
LLVMTargetMachine : Type
LLVMTargetMachine = CPtr
public export
LLVMMemoryBuffer : Type
LLVMMemoryBuffer = CPtr
public export
LLVMAttribute : Type
LLVMAttribute = CPtr
public export
LLVMUse : Type
LLVMUse = CPtr
public export
LLVMDiagnosticInfo : Type
LLVMDiagnosticInfo = CPtr
public export
LLVMComdat : Type
LLVMComdat = CPtr
public export
LLVMModuleFlag : Type
LLVMModuleFlag = CPtr
public export
LLVMContextYieldType : Type 
LLVMContextYieldType = CPtr -> CPtr -> PM ()

public export 
LLVMBlock : Type 
LLVMBlock = CPtr
-- TODO: Contexts?
namespace CPrim 
  -- Contexts 
  %runElab (wrap' "libLLVM-20") `[
    LLVMContextCreate : PM LLVMContext
    LLVMGetGlobalContext : PM LLVMContext
    LLVMContextDispose : LLVMContext -> PM ()
  ]

  -- Modules
  %runElab (wrap' "libLLVM-20") `[
    LLVMModuleCreateWithName : String -> PM CPtr
    LLVMModuleCreateWithNameInContext : String -> CPtr -> PM CPtr
    LLVMCloneModule : CPtr -> PM CPtr
    LLVMDisposeModule : CPtr -> PM ()
    LLVMSetModuleIdentifier : CPtr -> String -> PM ()
    LLVMGetModuleIdentifier : CPtr -> PM String
    LLVMAddFunction : CPtr -> String -> LLVMType -> PM LLVMValue
    LLVMGetDataLayout : LLVMModule -> PM String 
    LLVMSetDataLayout : LLVMModule -> String -> PM ()
    LLVMGetTarget : LLVMModule -> PM String
    LLVMSetTarget : LLVMModule -> String -> PM ()
  ]
  
  -- Types
  %runElab (wrap' "libLLVM-20") `[
    LLVMPrintTypeToString : CPtr -> PM String
    LLVMIntType : CUnsigned -> PM LLVMType
    LLVMFloatType : PM LLVMType
    LLVMDoubleType : PM LLVMType
    LLVMFunctionType : LLVMType -> CList LLVMType -> CUnsigned -> Int -> PM LLVMType
    LLVMStructCreateNamed : CPtr -> String -> PM CPtr
    LLVMStructTypeInContext : CPtr -> CList LLVMType -> CUnsigned -> Int -> PM CPtr
    LLVMStructSetBody : CPtr -> CList CPtr -> CUnsigned -> Int -> PM ()
    LLVMStructType :  CList LLVMType -> CUnsigned -> Int -> PM LLVMType
    LLVMArrayType : LLVMType -> CUnsigned -> PM LLVMType
    LLVMArrayType2 : LLVMType -> CUInt64 -> PM LLVMType
    LLVMPointerType : LLVMType -> CUnsigned -> PM LLVMType
    LLVMPointerTypeInContext : LLVMContext -> PM LLVMType
    LLVMScalableVectorType : LLVMType -> CUnsigned -> PM LLVMType
    LLVMVectorType : LLVMType -> CUnsigned -> PM LLVMType
    LLVMLabelType : PM LLVMType
    LLVMVoidType : PM LLVMType
    LLVMMetadataTypeInContext : CPtr -> PM LLVMType
    LLVMTokenTypeInContext : CPtr -> PM LLVMType
  ]
  -- Values (scalar) TODO: More functions
  %runElab (wrap' "libLLVM-20") `[
    LLVMTypeOf : CPtr -> PM CPtr
    LLVMPrintValueToString : CPtr -> PM String
    LLVMGetValueContext : CPtr -> PM CPtr
    LLVMConstInt : LLVMType -> CULongLong -> LLVMBool -> PM LLVMValue
  ]

  -- Constants (composite)
  %runElab (wrap' "libLLVM-20") `[
    LLVMConstArray : LLVMType -> CList LLVMValue -> CUnsigned -> PM LLVMValue
    LLVMConstNamedStruct : LLVMType -> CList LLVMValue -> CUnsigned -> PM LLVMValue
    LLVMConstString : String -> CUnsigned -> Int -> PM LLVMValue
    LLVMConstStruct : CList LLVMValue -> CUnsigned -> Int -> PM LLVMValue 
    LLVMConstVector : CList LLVMValue -> CUnsigned -> PM LLVMValue
    LLVMGetAggregateElement : CPtr -> CUnsigned -> PM LLVMValue
  ]

  -- Constant expressions
  %runElab (wrap' "libLLVM-20") `[
    LLVMConstAdd : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstNSWAdd : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstNUWAdd : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstSub : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstNSWSub : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstNUWSub : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstMul : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstNSWMul : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstNUWMul : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstAnd : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstOr : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstXor : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstICmp : Int -> LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstFCmp : Int -> LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstShl : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstLShr : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstAShr : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstGEP2 : LLVMType -> LLVMValue -> CList LLVMValue -> CUnsigned -> PM LLVMValue
    LLVMConstInBoundsGEP2 : LLVMType -> LLVMValue -> CList LLVMValue -> CUnsigned -> PM LLVMValue
    LLVMConstTrunc : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstSExt : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstZExt : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstFPTrunc : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstFPExt : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstUIToFP : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstSIToFP : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstFPToUI : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstFPToSI : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstPtrToInt : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstIntToPtr : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstBitCast : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstAddrSpaceCast : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstZExtOrBitCast : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstSExtOrBitCast : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstTruncOrBitCast : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstPointerCast : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstIntCast : LLVMValue -> LLVMType -> LLVMBool -> PM LLVMValue
    LLVMConstFPCast : LLVMValue -> LLVMType -> PM LLVMValue
    LLVMConstSelect : LLVMValue -> LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstExtractElement : LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstInsertElement : LLVMValue -> LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstShuffleVector : LLVMValue -> LLVMValue -> LLVMValue -> PM LLVMValue
    LLVMConstExtractValue : LLVMValue -> CList CUnsigned -> CUnsigned -> PM LLVMValue
    LLVMConstInsertValue : LLVMValue -> LLVMValue -> CList CUnsigned -> CUnsigned -> PM LLVMValue
    LLVMBlockAddress : LLVMValue -> LLVMValue -> PM LLVMValue
  ]

  -- Global variables
  %runElab (wrap' "libLLVM-20") `[
    LLVMAddGlobal : CPtr -> LLVMType -> String -> PM LLVMValue
    LLVMAddGlobalInAddressSpace : CPtr -> LLVMType -> String -> CUnsigned -> PM LLVMValue
    LLVMGetNamedGlobal : CPtr -> String -> PM LLVMValue
    LLVMGetFirstGlobal : CPtr -> PM LLVMValue
    LLVMGetLastGlobal : CPtr -> PM LLVMValue
    LLVMGetNextGlobal : LLVMValue -> PM LLVMValue
    LLVMGetPreviousGlobal : LLVMValue -> PM LLVMValue
    LLVMDeleteGlobal : LLVMValue -> PM ()
    LLVMGetInitializer : LLVMValue -> PM LLVMValue
    LLVMSetInitializer : LLVMValue -> LLVMValue -> PM ()
    LLVMIsThreadLocal : LLVMValue -> PM LLVMBool
    LLVMSetThreadLocal : LLVMValue -> LLVMBool -> PM ()
    LLVMIsGlobalConstant : LLVMValue -> PM LLVMBool
    LLVMSetGlobalConstant : LLVMValue -> LLVMBool -> PM ()
    LLVMGetThreadLocalMode : LLVMValue -> PM Int
    LLVMSetThreadLocalMode : LLVMValue -> Int -> PM ()
    LLVMIsExternallyInitialized : LLVMValue -> PM LLVMBool
    LLVMSetExternallyInitialized : LLVMValue -> LLVMBool -> PM ()
  ]

  -- Global aliases
  %runElab (wrap' "libLLVM-20") `[
    LLVMAddAlias : CPtr -> LLVMType -> LLVMValue -> String -> PM LLVMValue
    LLVMGetNamedGlobalAlias : CPtr -> String -> PM LLVMValue
    LLVMGetFirstGlobalAlias : CPtr -> PM LLVMValue
    LLVMGetLastGlobalAlias : CPtr -> PM LLVMValue
    LLVMGetNextGlobalAlias : LLVMValue -> PM LLVMValue
    LLVMGetPreviousGlobalAlias : LLVMValue -> PM LLVMValue
    LLVMAliasGetAliasee : LLVMValue -> PM LLVMValue
    LLVMAliasSetAliasee : LLVMValue -> LLVMValue -> PM ()
  ]

