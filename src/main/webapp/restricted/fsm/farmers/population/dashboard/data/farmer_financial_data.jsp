<%--
  Created by IntelliJ IDEA.
  User: Mutale Chanda
  Date: 9/23/2015
  Time: 9:08 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.SavingsAccountTransactions" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.Transaction" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.util.*" %>
<%

  // set content type and xml tag
  response.addHeader("Expires","-1");
  response.addHeader("Pragma","no-cache");
  response.setContentType("text/xml");

  final String monthlyTransactionsRequest = "monthly";
  final String summaryTransactionsRequest = "summary";
  final String dataRequested = request.getParameter("data");
  //change the format for transactions now
  Integer jan= 0,feb= 0,mar= 0,apr= 0,may= 0,jun= 0,jul= 0,aug= 0,sept= 0,oct= 0,nov= 0,dec = 0;
  Map<String,Integer> monthlyTransactionMap = new HashMap<String,Integer>();
  Map<String,String> monthlyColorMap = new HashMap<String,String>();

  try{
    SavingsAccountTransactions savingsAccountTransactions = (SavingsAccountTransactions) session.getAttribute("farmerTransactions");
    if(savingsAccountTransactions!=null) {
      try {
        System.out.println("dataRequested = " + dataRequested);
        if (dataRequested.contains(monthlyTransactionsRequest)) {
          System.out.println("savingsAccountTransactions.getAccountNo() = " + savingsAccountTransactions.getAccountNo());
          List<Transaction> transactionList = savingsAccountTransactions.getTransactions();
          System.out.println("transactionList.size() = " + transactionList.size());
          out.println("<data>");
          for (Transaction transaction : transactionList) {
            List<Integer> date = transaction.getDate();
            int month = date.get(1);
            // output data in XML format
            switch (month) {
              case 1:
                monthlyTransactionMap.put("Jan", jan++);
                monthlyColorMap.put("Jan", "#82E0AA");
                break;
              case 2:
                monthlyTransactionMap.put("Feb", feb++);
                monthlyColorMap.put("Feb", "#ABEBC6");
                break;
              case 3:
                monthlyTransactionMap.put("Mar", mar++);
                monthlyColorMap.put("Mar", "#58D68D");
                break;
              case 4:
                monthlyTransactionMap.put("Apr", apr++);
                monthlyColorMap.put("Apr", "#2ECC71");
                break;
              case 5:
                monthlyTransactionMap.put("May", may++);
                monthlyColorMap.put("May", "#FAD7A0");
                break;
              case 6:
                monthlyTransactionMap.put("Jun", jun++);
                monthlyColorMap.put("Jun", "#F8C471");
                break;
              case 7:
                monthlyTransactionMap.put("Jul", jul++);
                monthlyColorMap.put("Jul", "#F5B041");
                break;
              case 8:
                monthlyTransactionMap.put("Aug", aug++);
                monthlyColorMap.put("Aug", "#F0B27A");
                break;
              case 9:
                monthlyTransactionMap.put("Sep", sept++);
                monthlyColorMap.put("Sep", "#EAEDED");
                break;
              case 10:
                monthlyTransactionMap.put("Oct", oct++);
                monthlyColorMap.put("Oct", "#BFC9CA");
                break;
              case 11:
                monthlyTransactionMap.put("Nov", nov++);
                monthlyColorMap.put("Nov", "#AAB7B8");
                break;
              case 12:
                monthlyTransactionMap.put("Dec", dec++);
                monthlyColorMap.put("Dec", "#AEB6BF");
                break;

              default:
                break;

            }
          }

          Set<String> keys = monthlyTransactionMap.keySet();
          List<String> months = new ArrayList<String>(keys);
          Integer transactions;
          for (String month : months) {
            transactions = monthlyTransactionMap.get(month);
            out.println("<item>");
            out.println("<transactions>");
            out.println(transactions);
            out.println("</transactions>");
            out.println("<month>");
            out.println(month);
            out.println("</month>");
            out.println("<color>");
            out.println(monthlyColorMap.get(month));
            out.println("</color>");
            out.println("</item>");
          }
          //now write everything out
          out.write("</data>");

        } else if (dataRequested.contains(summaryTransactionsRequest)) {
          String scheme = request.getParameter("scheme");
          if (scheme.contains("FISP")) {

            out.println("<data>");
            out.println("<item>");
            out.println("<total>");
            out.println(CurrencyFormatter.format(savingsAccountTransactions.getSummary().getTotalDeposits().floatValue(), "######.##"));
            out.println("</total>");
            out.println("<activity>");
            out.println("Deposits");
            out.println("</activity>");
            out.println("<color>");
            out.println("#2ECC71");
            out.println("</color>");
            out.println("</item>");
            out.println("<item>");
            out.println("<total>");
            out.println(CurrencyFormatter.format(savingsAccountTransactions.getSummary().getTotalWithdrawals().floatValue(), "######.##"));
            out.println("</total>");
            out.println("<activity>");
            out.println("Withdrawals");
            out.println("</activity>");
            out.println("<color>");
            out.println("#E74C3C");
            out.println("</color>");
            out.println("</item>");
            out.write("</data>");

          } else {

            out.println("<data>");
            out.println("<item>");
            out.println("<total>");
            out.println(CurrencyFormatter.format(savingsAccountTransactions.getSummary().getTotalDeposits().floatValue(), "######.##"));
            out.println("</total>");
            out.println("<activity>");
            out.println("Deposits");
            out.println("</activity>");
            out.println("<color>");
            out.println("#2ECC71");
            out.println("</color>");
            out.println("</item>");
            out.println("<item>");
            out.println("<total>");
            out.println(CurrencyFormatter.format(savingsAccountTransactions.getSummary().getTotalWithdrawals().floatValue(), "######.##"));
            out.println("</total>");
            out.println("<activity>");
            out.println("Withdrawals");
            out.println("</activity>");
            out.println("<color>");
            out.println("#E74C3C");
            out.println("</color>");
            out.println("</item>");
            out.write("</data>");
          }
        }

      } catch (Throwable exception) {
        exception.printStackTrace();
      }
    }
  }catch(Exception ex){
  ex.printStackTrace();
  }
%>