import org.antlr.runtime.*;
class Smoke {
  public static void main(String[] args) throws Exception {
    RewriteParser parser = new RewriteParser(new CommonTokenStream(new RewriteLexer(new ANTLRStringStream("abc123"))));
    if (!"(123 abc)".equals(((org.antlr.runtime.tree.Tree) parser.a().getTree()).toStringTree())) throw new AssertionError();
    if (parser.getNumberOfSyntaxErrors() != 0) throw new AssertionError();
  }
}
