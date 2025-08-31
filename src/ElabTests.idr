module ElabTests

import public Language.Reflection
-- Numerical operators
export infixr 7 #::# 
-- Utility operators
export infixr 9 #.# 
export infixr 0 #$#
export infixr 0 #@#
export infixr 0 #->#
%language ElabReflection
 
%default covering
public export
interface Newtype a where 
  constructor MkNewtype
  box : AnyPtr -> a
  unbox : a -> AnyPtr
 
EFunction : Type -> Type -> Type
EFunction a b = (List a, b)
 
mkVar : Name -> TTImp 
mkVar n = IVar emptyFC n
  
getType : TTImp -> Elab Type
getType t = check t
  
arrayLib : String -> String 
arrayLib f = "C:" ++ f ++ ",array"

%foreign (arrayLib "getAtIndex")
prim__getAtIndex : AnyPtr -> Int -> AnyPtr 
%foreign (arrayLib "setAtIndex")
prim__setAtIndex : AnyPtr -> Int -> AnyPtr -> PrimIO () 
%foreign (arrayLib "allocWithlength")
prim__allocWithLength : Int -> AnyPtr 
%foreign (arrayLib "isNull")
prim___isNull : AnyPtr -> Int 
%foreign (arrayLib "nullPtr")
prim__nullPtr : AnyPtr -> AnyPtr 
%foreign (arrayLib "getString")
prim__getString : AnyPtr -> Ptr Char
   
Transformer : Type 
Transformer = (a : Type) -> Elab (b : Type ** (a -> b))
CoTransformer : Type 
CoTransformer = (a : Type) -> Elab (b : Type ** (b -> a))
BiTransformer : Type
BiTransformer = (a : Type) -> Elab (b : Type ** lower : (a -> b) ** (b -> a))
altTransform : (a -> Elab b) -> (a -> Elab b) -> (a -> Elab b)
biToReg : BiTransformer -> Transformer
biToReg bi x = do
  (b ** f ** _) <- bi x
  pure (b ** f)
biToCo : BiTransformer -> CoTransformer
biToCo bi x = do 
  (b ** _ ** g) <- bi x
  pure (b ** g)
altTransform a b x = try (a x) (b x)
data RandomPtr = MkRandomPtr AnyPtr 
Newtype RandomPtr where 
  box = MkRandomPtr 
  unbox (MkRandomPtr a) = a
  
testType = `( RandomPtr -> Bool -> RandomPtr )
  
getListed : TTImp -> Elab (EFunction TTImp TTImp)
getListed input = case input of 
  IPi _ _ _ _ f t => do 
    (args , r) <- getListed t 
    pure ((f :: args) , (r))
  x => pure $ ([] , x)
  
(#$#) : TTImp -> (TTImp -> TTImp)
(#$#) f x = `(~f ~x) 
(#.#) : TTImp -> (TTImp -> TTImp)
(#.#) g f = `(~g . ~f)
(#->#) : TTImp -> (TTImp -> TTImp) 
(#->#) a b = `(~a -> ~b)
(#::#) a b = `(~a :: ~b)
  
mkLam : Name -> TTImp -> TTImp 
mkLam n r = ILam emptyFC MW ExplicitArg (Just n) (Implicit emptyFC False) r
(#@#) : TTImp -> TTImp -> Elab TTImp
(#@#) a b = do 
  sym <- genSym "arg" 
  let sym' = IVar emptyFC sym
  pure $ mkLam sym `(~a (~b ~sym'))
putListed : EFunction TTImp TTImp -> TTImp 
putListed ((i ::is), r) = i #-># (putListed (is, r))
putListed ([], r) = r
whine : (Maybe a) -> Elab a 
whine (Just x) = pure x
whine Nothing = fail "No value"
newtypeBoxing : BiTransformer 
newtypeBoxing a = do
  nt <- whine =<< search (Newtype a)
  let lowered : Type = AnyPtr
  let raise = box @{nt}
  let lower = unbox @{nt}
  pure (AnyPtr ** lower ** raise)
 
boolToInt : Bool -> Int
boolToInt True = 1 
boolToInt False = 0
booleanC : BiTransformer 
booleanC Bool = pure (Int ** boolToInt ** intToBool) 
booleanC _ = fail "Not bool"
simpleC : BiTransformer 
simpleC x = pure (x ** id ** id)
res : EFunction TTImp TTImp
res = %runElab getListed testType
test : String
test = "Hello from Idris2!"

interface TransLike t where 
  toTrans : t -> Transformer 
-- test2 = %runElab newtypeBoxing RandomPtr
tryTransform : Transformer -> Transformer
tryTransform t x = try (t x) ((biToReg simpleC) x)
  
tryCoTransform : CoTransformer -> CoTransformer 
tryCoTransform t x = try (t x) ((biToCo simpleC) x)
runBiTransform : BiTransformer -> (x : TTImp) -> Elab (ty : (Type, Type) ** ((fst ty -> snd ty), (snd ty -> fst ty)))
runBiTransform t x = do 
  x' : Type <- check x
  (b ** l ** r) <- t x'
  pure ((x', b) ** (l, r))
runTransform : Transformer -> (x : TTImp) -> Elab (ty : (Type, Type) ** (fst ty -> snd ty))
runTransform t x = do 
  x' : Type <- check x
  (b ** l) <- t x'
  pure ((x', b) ** (l))
runCoTransform : CoTransformer -> (x : TTImp) -> Elab (ty : (Type, Type) ** (snd ty -> fst ty))
runCoTransform t x = do 
  x' : Type <- check x
  (b ** l) <- t x'
  pure ((x', b) ** (l))
record Claimed where 
  constructor MkClaimed 
  vis : Visibility 
  opts : List FnOpt
  name : Name 
  ty : TTImp
  
defaultTransformer : Transformer 
defaultTransformer = tryTransform $ (\x => try (biToReg newtypeBoxing $ x) (biToReg booleanC $ x))
defaultCoTransformer : CoTransformer 
defaultCoTransformer = tryCoTransform $ (\x => try (biToCo newtypeBoxing $ x) (biToCo booleanC $ x))
breakDown : WithFC IClaimData -> Claimed
breakDown (MkFCVal _ (MkIClaimData _ vis opts (MkTy _ (MkFCVal _ name) ty))) = MkClaimed vis opts name ty
  
  
quoteEach : List a -> Elab (List TTImp)
quoteEach [] = pure []
quoteEach (x :: xs) = do 
  y <- quote x 
  ys <- quoteEach xs
  pure (y :: ys)
mkPrimType : EFunction (ty : (Type, Type) ** (fst ty -> snd ty)) (ty' : (Type, Type) ** (snd ty' -> fst ty')) -> Elab TTImp
mkPrimType (args', res') = do
  args1 <- quoteEach (snd . fst <$> args')
  res1 <- quote $ snd . fst $ res'
  pure $ putListed (args1, res1)
  
sequenceElab : List (Elab a) -> Elab (List a)
sequenceElab (x :: xs) = do 
  y <- x 
  ys <- sequenceElab xs
  pure (y :: ys)
sequenceElab [] = pure []
mkErased : (ty : (Type, Type) ** (fst ty -> snd ty)) -> Elab TTImp
mkErased (ty ** f) = do 
  f' <- quote f 
  pure f'
mkCoErased : (ty : (Type, Type) ** (snd ty -> fst ty)) -> Elab TTImp
mkCoErased (ty ** g) = do 
  g' <- quote g 
  pure g'
 
mkWithPrimExpr : (prim : TTImp) -> EFunction (ty : (Type, Type) ** (fst ty -> snd ty)) (ty' : (Type, Type) ** (snd ty' -> fst ty')) -> Elab TTImp
mkWithPrimExpr p (args', res') = do
    args1 <- sequenceElab (mkErased <$> args')
    let args2 = args1
    res1 <- mkCoErased res'
    go (args2 ,res1)
   where 
     go : (List TTImp, TTImp) -> Elab TTImp
     go ([], t) = pure (t #.# p)
     go ((x :: xs), t) = do 
       f <- go (xs, t) 
       g <- (f #@# x) 
       pure g
  
foriegnDecl : String -> Name -> TTImp -> Elab Decl
foriegnDecl s n i = pure $ IClaim (MkFCVal emptyFC (MkIClaimData MW Private [ForeignFn $ [!(quote s)]] (MkTy emptyFC (MkFCVal emptyFC n) i)))
simpleDecl : {default Export vis : Visibility} -> {default [] opts : List FnOpt} -> Name -> TTImp -> Elab Decl
simpleDecl {vis} {opts} n t = pure $ IClaim (MkFCVal emptyFC (MkIClaimData MW vis opts (MkTy emptyFC (MkFCVal emptyFC n) t)))
export
simpleDef : Name -> TTImp -> Elab Decl
simpleDef n t = do 
  pure $ IDef emptyFC n [(PatClause emptyFC (mkVar n) t)]
export
wrapper : (path : String) -> {default defaultTransformer t : Transformer} -> {default defaultCoTransformer coT : CoTransformer} -> Decl -> Elab (List Decl)
wrapper path {t} {coT} (IClaim claim) = do
  let claimed = breakDown claim 
  --logSugaredTerm "wrap" 0 "claimed" claimed.ty
  --logMsg "wrap" 0 (show claimed.name)
  (args, res) <- getListed claimed.ty 
  let primName0 = "prim__" ++ (show claimed.name)
  primName1 <- genSym primName0
  --logMsg "wrap" 0 (show primName1)
  args' <- (traverse (runTransform t) args) 
  res' <- ((runCoTransform coT) res)
  let ft = (args', res') 
  primType <- mkPrimType ft
  --logSugaredTerm "wrap" 0 "primType" primType
  primTerm <- mkWithPrimExpr (IVar emptyFC primName1) (args', res')
  logSugaredTerm "wrap" 0 "primTerm" primTerm
  --logTerm "wrap" 0 "primTerm" primTerm
  let fullFor = "C:" ++ (show claimed.name) ++ path
  fdc <- foriegnDecl fullFor primName1 primType
  sdc <- simpleDecl claimed.name claimed.ty
  -- sdf <- simpleDef claimed.name primTerm
  --logMsg "sdf" 0 (show sdf)
  logMsg "fdc" 0 (show fdc)
  logMsg "sdc" 0 (show sdc)
  -- declare [fdc, sdc, sdf]
  pure [fdc, sdc]
wrapper path _ = fail "not decl"
export
wrap : (path : String) -> List Decl -> Elab (List Decl)
wrap s (d::ds) = do 
  r0 <- wrapper s d 
  rs <- wrap s ds
  pure $ r0 <+> rs
wrap _ [] = pure []
export
wrap' : (path : String) -> List Decl -> Elab ()
wrap' p l = do 
  r <- wrap p l
  declare r
  pure () 
 
