<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%
	Beneficiary beneficiary = (Beneficiary) session.getAttribute(Beneficiary.class.getName());
	Long farmerId = beneficiary.getBeneficiaryId();
	// set content type and xml tag
	response.addHeader("Expires","-1");
	response.addHeader("Pragma","no-cache");
	response.setContentType("text/xml");
	Connection connection = DatabaseConnector.getConnection();
	PreparedStatement statement = null;
	ResultSet rs = null;
	/*String purchasesQuery = " SELECT SUM(purchasePrice * qtyReceived)  AS income, MONTH(cp.creationTime) AS saleMonth " +
			" FROM commodity_purchases cp " +
			" WHERE cp.deliveredBy = ? " +
			" AND cp.purchasePrice > 0 " +
			" GROUP BY saleMonth ";*/

	String purchasesQuery = " SELECT SUM(cp.purchasePrice * cp.qtyReceived) as income, COUNT(cp.purchaseId) AS transactions, MONTH(cp.creationTime) AS saleMonth, YEAR(cp.creationTime) AS saleYear " +
			 " FROM commodity_purchases cp, beneficiaries b " +
			" WHERE cp.deliveredBy = b.beneficiaryId " +
			" AND b.beneficiaryId = ? " +
			" GROUP BY saleMonth " +
			" ORDER BY saleYear, saleMonth ASC ";
	try{
		statement = connection.prepareStatement(purchasesQuery);
		statement.setLong(1,farmerId);
		out.println("<data>");
		rs = statement.executeQuery();
		Double income;
		int month;
		String saleYear;
		String paymentMonth ="";
		while(rs.next()){
			income = rs.getDouble("income");
			month = rs.getInt("saleMonth");
			saleYear = rs.getString("saleYear");
			saleYear = saleYear.substring(2,4);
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
			out.println("<sales>");
			out.println(CurrencyFormatter.format(income.floatValue()/1000, "###,###.##"));
			out.println("</sales>");
			out.println("<month>");
			out.println(paymentMonth+", "+saleYear);
			out.println("</month>");
			out.println("</item>");
		}
		out.write("</data>");
	}catch(Exception ex){
		ex.printStackTrace();
	} finally{
		try{
			if(rs!=null) {
				rs.close();
			}
			if(statement!=null)
				statement.close();
			if(connection!=null)
				connection.close();
		}catch(SQLException sqe){
			sqe.printStackTrace();
		}
	}
%>