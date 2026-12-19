<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>

<%--
Created by IntelliJ IDEA.
User: marcus.achiume
Date: Jul 20, 2010
Time: 1:01:41 PM
To change this template use File | Settings | File Templates.
--%>
<%
	//testing git upload
	// set content type and xml tag
	response.addHeader("Expires", "-1");
	response.addHeader("Pragma", "no-cache");
	response.setContentType("text/xml");
	Connection connection = null;
	Statement statement = null;
	ResultSet resultSet = null;

	connection = DatabaseConnector.getConnection();
	try {
		String catalogQuery = "SELECT typeId,typeName FROM input_types order by typeName ASC " ;
		//and limit statements
		statement = connection.createStatement();
		resultSet = statement.executeQuery(catalogQuery);
		String typeName;
		long typeId;
		out.println("<complete>");
		while (resultSet.next()) {
			typeId = resultSet.getLong("typeId");
			typeName = resultSet.getString("typeName");
			out.println("<option value='" + typeName + "'>"+typeName+"</option>");
		}
		out.write("</complete>");
	} catch (Exception ex) {
		ex.printStackTrace();
	} finally {

		try {
			if (resultSet != null)
				resultSet.close();
			if (statement != null)
				statement.close();
			if (connection != null)
				connection.close();


		} catch (SQLException sqe) {
			sqe.printStackTrace();
		}

	}
%>
