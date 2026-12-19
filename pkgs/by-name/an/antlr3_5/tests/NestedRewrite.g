grammar NestedRewrite;
options { output=AST; }
a : A B C D -> (A B (C D)?)?;
A : 'a'; B : 'b'; C : 'c'; D : 'd';
