" Vim syntax file
" Language: Maple
" Description: Syntax highlighting for Maple plain-text source files

if exists('b:current_syntax')
  finish
endif

let s:cpo_save = &cpo
set cpo&vim

syn case match
silent! syn iskeyword 48-57,_,A-Z,a-z

" Keep typo/error groups visible even inside transparent delimiter zones.
syn match mapleError '[)\]}]'
syn match mapleParenError '[\]}]' contained
syn match mapleBracketError '[)}]' contained
syn match mapleBraceError '[)\]]' contained

" Balanced delimiters.
syn region mapleParenZone   matchgroup=mapleDelimiter start='('  end=')'  transparent contains=ALLBUT,mapleError,mapleParenError,mapleBracketError,mapleBraceError,mapleStringError,mapleBlockCommentError
syn region mapleBracketZone matchgroup=mapleDelimiter start='\[' end='\]' transparent contains=ALLBUT,mapleError,mapleParenError,mapleBracketError,mapleBraceError,mapleStringError,mapleBlockCommentError
syn region mapleBraceZone   matchgroup=mapleDelimiter start='{'  end='}'  transparent contains=ALLBUT,mapleError,mapleParenError,mapleBracketError,mapleBraceError,mapleStringError,mapleBlockCommentError

" Comments.  Maple supports # line comments, line-comment continuation with a
" trailing non-escaped backslash, and nested (* ... *) block comments.
syn keyword mapleTodo TODO FIXME NOTE NOTES XXX HACK BUG contained
syn keyword mapleDebug DEBUG contained
syn cluster mapleCommentGroup contains=mapleTodo,mapleDebug,@Spell
syn region mapleLineComment  start='#'   skip='\\$' end='$'   keepend contains=@mapleCommentGroup
syn region mapleBlockComment start='(\*' end='\*)' keepend extend contains=@mapleCommentGroup,mapleBlockComment
syn match  mapleBlockCommentError '(\*' contained

" Strings, quoted names, and unevaluation quotes.
syn match  mapleEscape '\\.' contained
syn region mapleString start=+"+ skip=+\\\\\|\\"+ end=+"+ keepend oneline contains=mapleEscape,@Spell
syn match  mapleStringError +"\([^"\\]\|\\.\)*$+ contains=mapleEscape
syn region mapleName start=+`+ skip=+``+ end=+`+ keepend contains=mapleEscape
syn region mapleUneval start=+'+ end=+'+ keepend contains=ALLBUT,mapleError,mapleParenError,mapleBracketError,mapleBraceError,mapleStringError,mapleBlockCommentError

" Maple preprocessor directives.  These must begin in column 1.
syn keyword maplePreProcKeyword include define undef ifdef ifndef elifdef elifndef elif else endif file contained
syn match   mapleMacro '\<__[A-Z][A-Z0-9_]*__\>'

" Numbers.  Split trailing-dot floats from ranges so 1..10 keeps .. as an operator.
syn match mapleNumber '\<\d\+\.\d\+\([eE][+-]\=\d\+\)\=\>'
syn match mapleNumber '\<\d\+\.\(\.\)\@!\([eE][+-]\=\d\+\)\=\>'
syn match mapleNumber '\<\.\d\+\([eE][+-]\=\d\+\)\=\>'
syn match mapleNumber '\<\d\+[eE][+-]\=\d\+\>'
syn match mapleNumber '\<\d\+\>'

" Ditto operators for interactive code that is saved into files.
syn match mapleDitto '%%%\|%%\|%'

" Reserved words from Maple's keyword list, split into semantic groups.
syn keyword mapleConditional if then elif else fi
syn match   mapleConditional '\<end\s\+if\>'

syn keyword mapleRepeat for from by to while do od
syn match   mapleRepeat '\<end\s\+do\>'

syn keyword mapleException try catch finally
syn keyword mapleModule module export use
syn match   mapleModule '\<end\s\+module\>'

syn keyword mapleProcedure proc local global option options description error return break next
syn match   mapleProcedure '\<end\s\+proc\>'

syn keyword mapleStatement read save quit done stop uses
syn keyword mapleOperatorKeyword and assuming in implies intersect minus mod not or subset union xor
syn match   mapleOperatorKeyword '\<\(and\|assuming\|in\|implies\|intersect\|minus\|mod\|not\|or\|subset\|union\|xor\)\~\>'

" Common constants and special global names.
syn keyword mapleBoolean true false FAIL
syn keyword mapleConstant NULL Pi I Catalan gamma infinity undefined Digits Order libname _EnvAllSolutions _EnvExplicit _EnvFormal _EnvHorizontalName _Envsignum0
syn match   mapleSpecial '\[\]\|{}'

" Common type names used in :: annotations and type(...) calls.
syn keyword mapleType algebraic anything array boolean complex constant equation even float fraction function indexed integer list listlist matrix name negative nonnegative nonposint numeric odd posint positive procedure rational realcons set specfunc string symbol table uneval vector Vector Matrix Array

" Frequently used top-level packages. This is NOT EXHAUSTIVE.
syn keyword maplePackage ArrayTools Cache CodeGeneration CodeTools ContextMenu CurveFitting DEtools DifferentialAlgebra DifferentialGeometry DiscreteTransforms DocumentTools Domains ExcelTools ExternalCalling FileTools GraphTheory Groebner GroupTheory IntegerRelations LargeExpressions LibraryTools LinearAlgebra LinearFunctionalSystems LinearOperators ListTools Logic Maplets MathematicalFunctions MathML Matlab MatrixPolynomialAlgebra MmaTranslator NumberTheory Optimization OreTools OrthogonalSeries PDEtools Physics PolynomialIdeals PolynomialTools QDifferenceEquations RandomTools RationalNormalForms RealDomain RegularChains RootFinding ScientificConstants ScientificErrorAnalysis Sockets SoftwareMetrics SolveTools Statistics StringTools Student SumTools Threads TypeTools Units VariationalCalculus VectorCalculus Worksheet XMLTools
syn keyword maplePackage algcurves codegen combinat combstruct diffalg difforms finance genfunc geom3d geometry gfun group inttrans linalg liesymm networks numapprox numtheory orthopoly padic plots plottools powseries process simplex stats student sumtools tensor

" Common library and mathematical functions.
syn keyword mapleFunction D Diff Eval Int Limit Product RootOf Sum abs add addressof alias allvalues anames animate append applyop arccos arccosh arccot arccoth arccsc arccsch arcsec arcsech arcsin arcsinh arctan arctanh array assign assigned assume asympt attribute cat ceil coeff coeffs collect combine convert copy cos cosh cot coth csc csch degree denom diff disassemble dsolve entries eval evala evalb evalc evalf evalhf evalm evaln evalr exp expand factor factors fclose feof fflush floor fopen forget fprintf frontend fscanf fsolve gcd gcdex has hasfun hasoption hastype help history icontent identity ifactor ifactors igcd igcdex ilcm indets int interface interp iquo irem iroot is iscont isolve isprime isqrfree isqrt issqr kernelopts lcm lhs limit ln log map map2 max member min modp mul nargs nextprime normal nops numer op parse piecewise plot plot3d pointplot prem prevprime print printf product protect quo rand randomize randpoly readlib remove restart rhs root roots round rsolve scanf searchtext select seq series sign signum simplify sin sinh solve sort sprintf sqrt sscanf subs subsop sum table tan tanh taylor time traperror trunc type unapply unassign unprotect userinfo value verify whattype with zip
syn keyword mapleFunction AiryAi AiryBi BesselI BesselJ BesselK BesselY Beta Catalan Chi Ci Dirac EllipticE EllipticF EllipticK EllipticPi FresnelC FresnelS GAMMA HankelH1 HankelH2 Heaviside LambertW LegendreE LegendreF LegendreK LegendrePi MeijerG Psi WeberE WeierstrassP WeierstrassPPrime WeierstrassSigma WeierstrassZeta Zeta erf erfc hypergeom polylog

" User-defined or package-qualified procedure calls.
syn match mapleFunctionCall '\<\h\w*\>\s*('me=e-1
syn match mapleQualifiedName '\<\h\w*\>\s*:-\s*\(`[^`]*`\|\h\w*\)' contains=maplePackage,mapleOperator,mapleName
syn match mapleQualifiedFunction '\<\h\w*\>\s*:-\s*\(`[^`]*`\|\h\w*\)\s*('me=e-1 contains=maplePackage,mapleOperator,mapleName

" Operators and delimiters.
syn match mapleDelimiter '[,;:]'
syn match mapleOperator '[-+*/^=<>$&|~!@]'
syn match mapleOperator '\.'
syn match mapleOperator '&\h\w*\~\='
syn match mapleOperator '||\~'
syn match mapleOperator '\(+\|-\|\*\|/\|\^\|<\|<=\|>\|>=\|<>\|=\|@\|@@\|!\|\.\|\$\)\~'
syn match mapleOperator ':-\|::\|:=\|->\|@@\|<=\|>=\|<>\|||'
syn match mapleRange '\.\.'

" Help requests.
syn match mapleHelp '^\s*?\{1,3}\h\w*'

" Preprocessor lines must outrank the ordinary $ sequence operator.
syn match maplePreProc '^\$\(include\|define\|undef\|ifdef\|ifndef\|elifdef\|elifndef\|elif\|else\|endif\|file\)\>.*$' contains=maplePreProcKeyword,mapleString,mapleName,mapleNumber,mapleLineComment,mapleMacro

syn sync minlines=100
syn sync maxlines=1000

hi def link mapleTodo Todo
hi def link mapleDebug Debug
hi def link mapleLineComment Comment
hi def link mapleBlockComment Comment
hi def link mapleBlockCommentError Error
hi def link mapleString String
hi def link mapleStringError Error
hi def link mapleEscape SpecialChar
hi def link mapleName Identifier
hi def link mapleUneval Special
hi def link maplePreProc PreProc
hi def link maplePreProcKeyword PreProc
hi def link mapleMacro Macro
hi def link mapleNumber Number
hi def link mapleDitto Special
hi def link mapleConditional Conditional
hi def link mapleRepeat Repeat
hi def link mapleException Exception
hi def link mapleModule Structure
hi def link mapleProcedure Statement
hi def link mapleStatement Statement
hi def link mapleOperatorKeyword Operator
hi def link mapleBoolean Boolean
hi def link mapleConstant Constant
hi def link mapleSpecial Special
hi def link mapleType Type
hi def link maplePackage Include
hi def link mapleFunction Function
hi def link mapleFunctionCall Function
hi def link mapleQualifiedName Identifier
hi def link mapleQualifiedFunction Function
hi def link mapleRange Operator
hi def link mapleOperator Operator
hi def link mapleDelimiter Delimiter
hi def link mapleError Error
hi def link mapleParenError Error
hi def link mapleBracketError Error
hi def link mapleBraceError Error
hi def link mapleHelp Special

let b:current_syntax = 'maple'

let &cpo = s:cpo_save
unlet s:cpo_save
