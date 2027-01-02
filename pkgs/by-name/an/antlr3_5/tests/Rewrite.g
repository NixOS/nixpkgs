grammar Rewrite;
options { output=AST; }
a : ID INT -> ^(INT ID);
ID : ('a'..'z')+;
INT : ('0'..'9')+;
