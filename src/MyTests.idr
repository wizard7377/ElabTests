module MyTests 
import ElabTests
import Language.Reflection

%language ElabReflection
export
otest : List Decl
otest = `[
    myFun : Bool -> Int 
    myFun = \x => boolToInt x
  ]

export 
otest' : List Decl 
otest' = %runElab wrap "LLVM" otest

export
ftest = %runElab (wrap "LLVM") `[
  f : RandomPtr -> Bool -> Int -> RandomPtr
  g : RandomPtr -> Bool -> Int -> RandomPtr
]

export
sdTest : Decl 
sdTest = %runElab simpleDef `{ h } `( \x => f x )
export
sdTest2 : String 
sdTest2 = show sdTest

