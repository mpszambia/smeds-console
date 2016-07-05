<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%

	// set content type and xml tag
	response.addHeader("Expires","-1");
	response.addHeader("Pragma","no-cache");
	response.setContentType("text/xml");
	Connection connection = null;
	PreparedStatement statement = null;
	ResultSet rs = null;
	Session hbSession = null;
	Long inputId = Long.valueOf(request.getParameter("productId"));
	try{
		// connect to database
        connection = DatabaseConnector.getConnection();
		statement = null;
		rs = null;

		String sql =
				"SELECT tt.receiptNumber,inp.inputName,tti.unitPriceAtSale,tti.quantity,l.locationName,o.organizationName " +
						" FROM terminal_transactions tt, terminal_transaction_items tti, locations l, organizations o, inputs inp " +
						" WHERE tt.locationId = l.locationId " +
						" AND tt.transactionId = tti.parentSaleId " +
						" AND tti.productId = inp.inputId " +
						" AND o.organizationId = l.parentOrganizationId " +
						" AND inp.inputId = "+inputId;

		sql = " SELECT p.provinceName AS province, SUM(tti.quantity) AS totalVolume, p.provinceId AS provinceId " +
				" FROM terminal_transaction_items tti, locations l, provinces p, towns t, districts d " +
				" WHERE tti.locationId = l.locationId " +
				" AND d.provinceId = p.provinceId " +
				" AND l.townId = t.townId " +
				" AND t.districtId = d.districtId " +
				" AND tti.productId = " +inputId+
				" GROUP BY p.provinceName";
		// Execute the query
		statement = connection.prepareStatement(sql);
		rs = statement.executeQuery();
		String province;
		long volume = 0;
		// output data in XML format
		out.println("<data>");

		while (rs.next()) {
			volume = rs.getLong("totalVolume");
			province = rs.getString("province");
			String provinceId = rs.getString("provinceId");
			out.println("<item id='" + provinceId+"@"+province + "'>");
			out.println("<volume>");
			out.println(volume); //show millions of kwacha
			out.println("</volume>");
			out.println("<province>");
			out.println(province);
			out.println("</province>");
			out.println("</item>");

		}
		out.write("</data>");
	}catch(Exception ex){

	}finally{
		try{
			if(rs!=null)
				rs.close();
			if(statement!=null)
				statement.close();
			if(connection!=null)
				connection.close();
			if(hbSession!=null)
				hbSession.close();
		}catch(SQLException sqe){
			sqe.printStackTrace();
		}
	}
%>