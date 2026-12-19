<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%

	String selection = request.getParameter("selection");
	String[] values = selection.split("@");
	String locationId = values[0];
	String month = values[1];
	String commodityId = values[2];
	// set content type and xml tag
	response.addHeader("Expires","-1");
	response.addHeader("Pragma","no-cache");
	response.setContentType("text/xml");
	Connection connection = DatabaseConnector.getConnection();
	PreparedStatement statement = null;
	ResultSet rs = null;
	String purchasesQuery = " SELECT SUM(qtyReceived)  AS volume, DAY(cp.inspectionDate) AS saleDay " +
			" FROM commodity_purchases cp " +
			" WHERE cp.deliveredTo = ? " +
			" AND MONTH(cp.inspectionDate) = ? " +
			" GROUP BY saleDay; ";
	try{
		statement = connection.prepareStatement(purchasesQuery);
		statement.setLong(1, Long.parseLong(locationId));
		statement.setLong(2, Long.parseLong(month));
		out.println("<data>");
		rs = statement.executeQuery();
		int volume;
		int day;
		String selectedMonth = "";
		while(rs.next()){
			volume = rs.getInt("volume");
			day = rs.getInt("saleDay");

			out.println("<item>");
			out.println("<sales>");
			out.println(volume);
			out.println("</sales>");
			out.println("<saleDay>");
			out.println(day);
			out.println("</saleDay>");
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