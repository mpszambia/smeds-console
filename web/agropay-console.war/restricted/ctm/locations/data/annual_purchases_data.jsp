<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%
	String locationId = request.getParameter("locationId");
	String commodityId = request.getParameter("productId");
	// set content type and xml tag
	response.addHeader("Expires","-1");
	response.addHeader("Pragma","no-cache");
	response.setContentType("text/xml");
	Connection connection = DatabaseConnector.getConnection();
	PreparedStatement statement = null;
	ResultSet rs = null;
	String purchasesQuery = " SELECT SUM(qtyReceived)  AS volume, MONTH(cp.creationTime) AS saleMonth " +
			" FROM commodity_purchases cp " +
			" WHERE cp.deliveredTo = ? " +
			" AND cp.commodityId = ? " +
			" GROUP BY saleMonth ";
	try{
		statement = connection.prepareStatement(purchasesQuery);
		statement.setLong(1, Long.parseLong(locationId));
		statement.setLong(2, Long.parseLong(commodityId));
		out.println("<data>");
		rs = statement.executeQuery();
		int volume;
		int month;
		String paymentMonth ="";
		while(rs.next()){
			volume = rs.getInt("volume");
			month = rs.getInt("saleMonth");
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

			out.println("<item id='"+locationId+"@"+month+"@"+commodityId+"'>");
			out.println("<sales>");
			out.println(volume);
			out.println("</sales>");
			out.println("<month>");
			out.println(paymentMonth);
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