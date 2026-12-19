<%--
  Created by IntelliJ IDEA.
  User: Mutale Chanda
  Date: 9/23/2015
  Time: 9:08 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%

  // set content type and xml tag
  response.addHeader("Expires","-1");
  response.addHeader("Pragma","no-cache");
  response.setContentType("text/xml");


  Long farmerId = Long.valueOf(request.getParameter("farmerId"));

  Connection connection = null;
  PreparedStatement statement = null;
  ResultSet rs = null;
  try{
    // connect to database
    connection = DatabaseConnector.getConnection();
    statement = null;
    rs = null;
    String sql = "  SELECT SUM(rt.transactionTotal)  AS expenditure," +
            " IFNULL(MONTH(rt.transactionDate), MONTH(rt.creationTime))  AS purchaseMonth, " +
            " IFNULL(YEAR(rt.transactionDate), YEAR(rt.creationTime)) AS purchaseYear " +
            " FROM retail_transactions rt " +
            " WHERE rt.payeeId = ? " +
            " GROUP BY purchaseYear, purchaseMonth "+
            " ORDER BY purchaseYear, purchaseMonth ASC ";
    // Execute the query
    statement = connection.prepareStatement(sql);
    statement.setLong(1,farmerId);
    rs = statement.executeQuery();
    int month;
    String paymentMonth ="";
    String purchaseYear;
    Double expenditure = null;
    // output data in XML format
    out.println("<data>");
    int i = 1;
    while (rs.next()) {
      expenditure = rs.getDouble("expenditure");
      purchaseYear = rs.getString("purchaseYear");
      purchaseYear = purchaseYear.substring(2,4);
      month = rs.getInt("purchaseMonth");
      switch (month){
        case 1:
          paymentMonth = "Jan";
          break;
        case 2:
          paymentMonth = "Feb";
          break;
        case 3:
          paymentMonth = "Mar";
          break;
        case 4:
          paymentMonth = "Apr";
          break;
        case 5:
          paymentMonth = "May";
          break;
        case 6:
          paymentMonth = "Jun";
          break;
        case 7:
          paymentMonth = "Jul";
          break;
        case 8:
          paymentMonth = "Aug";
          break;
        case 9:
          paymentMonth = "Sep";
          break;
        case 10:
          paymentMonth = "Oct";
          break;
        case 11:
          paymentMonth = "Nov";
          break;
        case 12:
          paymentMonth = "Dec";
          break;

        default:
          break;

      }
      out.println("<item>");
      out.println("<expenditure>");
      out.println(CurrencyFormatter.format(expenditure.floatValue(),"###,###.##")); //show thousands of kwacha
      out.println("</expenditure>");
      out.println("<paymentMonth>");
      out.println(paymentMonth+", "+purchaseYear);
      out.println("</paymentMonth>");
      out.println("</item>");
      i++;
    }
    out.write("</data>");
  }catch(Exception ex){
    ex.printStackTrace();
  }finally{
    try{
      if(rs!=null)
        rs.close();
      if(statement!=null)
        statement.close();
      if(connection!=null)
        connection.close();
    }catch(SQLException sqe){
      sqe.printStackTrace();
    }
  }
%>