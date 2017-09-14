<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.mps.payments.merchants.lwsc.console.persistence.DatabaseConnector" %>
<%@ page import="java.sql.*" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
	response.setContentType("text/xml");
	response.addHeader("Expires","-1");
	response.addHeader("Pragma","no-cache");
	// set content type and xml tag
	Connection connection = DatabaseConnector.getConnection();
	// define variables from incoming values
	String filterValue = "";
	String filterQuery = "";
	boolean filterData = false;
	if (request.getParameter("filterValue") != null){
		filterValue = request.getParameter("filterValue");
		if(filterValue.length()>0){
			filterQuery = " and (channelName LIKE '%"+filterValue+"%') ";
			filterData = true;
		}
	}
	String posStart = "";
	if (request.getParameter("posStart") != null) {
		posStart = request.getParameter("posStart");
	} else {
		posStart = "0";
	}

	String count = "";
	if (request.getParameter("count") != null) {
		count = request.getParameter("count");
	} else {
		count = "500";
	}

	Statement statement = null;
	ResultSet resultSet = null;

	String channelQuery = "select channelId,channelName,channelCode,channelDescription,EDAMSTransType,merchantAccountNumber,username,pc.active " +
						" from payment_channels pc,users u " +
						" where pc.createdBy = u.userId ";


	if(filterData){
		channelQuery = channelQuery + filterQuery;
	}

	ResultSet rs = null;
	PreparedStatement count_statement = null;
	try{
		long totalCount = 0;
		if (posStart.equals("0")){
			String sqlCount = "Select count(*) as cnt from (" + channelQuery + ") as tbl";
			count_statement = connection.prepareStatement(sqlCount);
			rs = count_statement.executeQuery();
			rs.next();
			totalCount = rs.getLong("cnt");
			rs.close();
		}

		channelQuery = channelQuery +" order by channelName";

		// Execute the query
		statement = connection.createStatement();
		resultSet = statement.executeQuery(channelQuery);

		long channelId=0;
		String status="";
		String channelName="";
		String channelCode="";
		String channelDescription ="";
		String terminalId = "";
		String EDAMSTransType="";
		String createdBy="";
		boolean isActive=false;

		out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
		if(totalCount>0){
			while (resultSet.next()) {

				channelId =  resultSet.getLong("channelId");
				channelName = resultSet.getString("channelName");
				channelCode = resultSet.getString("channelCode");
				channelDescription =  resultSet.getString("channelDescription");
				terminalId = resultSet.getString("merchantAccountNumber");
				EDAMSTransType =  resultSet.getString("EDAMSTransType");
				createdBy =  resultSet.getString("username");
				isActive =  resultSet.getBoolean("pc.active");

				channelName = (channelName == null)?"":channelName;
				channelDescription = (channelDescription == null)?"": channelDescription;
				EDAMSTransType = (EDAMSTransType == null)?"":EDAMSTransType;
				createdBy = (createdBy == null)?"":createdBy;
				status = isActive?"Active":"Inactive";
				out.println("<row id='" + channelId + "'>");
				out.println("<cell>");
				out.println(channelName);
				out.println("</cell>");
				out.println("</row>");
			}
		}else{
			out.println("<row id='" + channelId + "'>");
			out.println("<cell>");
			out.println("<![CDATA[<center>&nbsp;<i>No payment channels found.</i></center>]]>");
			out.println("</cell>");
			out.println("</row>");
		}
	}catch(Exception ex){
		 ex.printStackTrace();
	}finally{
		out.write("</rows>");
		try {
			if (resultSet != null) {
				resultSet.close();
			}
			if (statement != null) {
				statement.close();
			}
			if(connection!=null) {
				connection.close();
			}
			if(count_statement!=null){
				count_statement.close();
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}
%>
