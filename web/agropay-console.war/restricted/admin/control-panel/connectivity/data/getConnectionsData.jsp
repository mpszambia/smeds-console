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

	// set content type and xml tag
	out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

	Connection connection = DatabaseConnector.getConnection();
	// define variables from incoming values
	String filterValue = "";
	String filterQuery = "";
	boolean filterData = false;
	if (request.getParameter("filterValue") != null){
		filterValue = request.getParameter("filterValue");
		if(filterValue.length()>0){
			filterQuery = " and (channelName LIKE '%"+filterValue+"%' ";
			filterData = true;
		}
	}
	String posStart = "";
	if (request.getParameter("posStart") != null) {
		posStart = request.getParameter("posStart");
	} else {
		posStart = "0";
	}

	Statement statement = null;
	ResultSet resultSet = null;

	String userQuery = "select * from service_locations,payment_channels where channelId = paymentChannelId ";


	if(filterData){
		userQuery = userQuery + filterQuery;
	}

	ResultSet rs = null;
	PreparedStatement count_statement = null;
	try{
		long totalCount = 0;
		if (posStart.equals("0")){
			String sqlCount = "Select count(*) as cnt from (" + userQuery + ") as tbl";
			count_statement = connection.prepareStatement(sqlCount);
			rs = count_statement.executeQuery();
			rs.next();
			totalCount = rs.getLong("cnt");
			rs.close();
		}

		userQuery = userQuery +" order by channelName;";
	
		// Execute the query
		statement = connection.createStatement();
		resultSet = statement.executeQuery(userQuery);

		long serviceId=0;
		String status="";
		String channelName="";
		String serviceName ="";
		String qName ="";
		boolean isActive=false;

		out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
		if(totalCount>0){
			while (resultSet.next()) {

				channelName = resultSet.getString("channelName");
				serviceName =  resultSet.getString("serviceName");
				qName =  resultSet.getString("qName");
				serviceId =  resultSet.getLong("id");

				channelName = (channelName == null)?"":channelName;
				serviceName = (serviceName == null)?"": serviceName;
				status = isActive?"Active":"Inactive";
				out.println("<row id='" + serviceId + "'>");
				out.println("<cell>");
				out.println("<![CDATA[<b>"+ channelName +
                            "</b></br> &nbsp; > Service:&nbsp;"+ serviceName +
                            "</br> &nbsp; > QName:&nbsp;"+qName +"]]>");
					out.println("</cell>");
					out.println("</row>");
			}
		}else{
		        out.println("<row id='" + serviceId + "'>");
				out.println("<cell>");
				out.println("<![CDATA[<center>&nbsp;<i>No Connections found for '"+filterValue+"'.</i></center>]]>");
				out.println("</cell>");
				out.println("</row>");
		}
	}catch(Exception ex){

}finally{
		out.write("</rows>");
		try {
				resultSet.close();
				connection.close();
				hbnSession.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
%>
