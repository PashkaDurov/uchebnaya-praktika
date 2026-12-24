import ru.practice.coinquest.Obmen;
class Proba {
 public static void main(String[] args) throws Exception {
  try(var a=new Obmen(1)){
   try(var b=new Obmen(2)){
    a.setMoi(2); b.setMoi(4);Thread.sleep(1200);
    System.out.println(a.getChuzhie()+" "+b.getChuzhie());
    if(a.getChuzhie()!=4 || b.getChuzhie()!=2)throw new AssertionError();
   }
   Thread.sleep(2100); if(a.getChuzhie()!=-1)throw new AssertionError();
   System.out.println("Disconnect OK");
  }
 }
}
