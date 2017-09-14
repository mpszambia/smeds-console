<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.mps.payments.merchants.lwsc.console.persistence.DatabaseConnector" %>
<%@ page import="com.mps.security.web.Role" %>
<%@ page import="com.mps.security.web.RoleUtil" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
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
			filterQuery = " where roleName LIKE '%"+filterValue+"%' ";
			filterData = true;
		}
	}

	System.out.println("filterQuery = " + filterQuery);
	Statement statement = null;
	ResultSet resultSet = null;
	try {



		String countUsersByRoles = "";

		countUsersByRoles = "select count(*) as numberOfUsers,roleid from user_roles group by roleId";

		ArrayList<Role> allRoles = RoleUtil.getRoles(filterQuery, "");
		statement = connection.createStatement();
		HashMap<Object, String> usersByRole = new HashMap<Object, String>();

		long roleId = 0;
		String roleName = "";
		boolean isActive = false;
		String status ="";
		int numberOfUsers = 0;


		resultSet = statement.executeQuery(countUsersByRoles);
		while (resultSet.next()) {

			usersByRole.put(resultSet.getObject("roleId"), resultSet.getObject("numberOfUsers").toString());
		}

		out.write("<rows>");
		if(allRoles.size()>0){
			for (int i = 0; i < allRoles.size(); i++) {
				Role rol =  allRoles.get(i);

				roleId = rol.getRoleId();
				roleName = rol.getRoleName();
				isActive = rol.getActive();
				roleName = (roleName == null)?"":roleName;
				status = isActive?"Active":"Inactive";

				if (usersByRole.size() > 0) {
					numberOfUsers = (usersByRole.get(rol.getRoleId()) == null)?0: Integer.parseInt(usersByRole.get(rol.getRoleId()));
				}

				out.println("<row id='" + roleId + "'>");
				out.println("<cell>");
				out.println("<![CDATA[<b>" + roleName+"</b>"+
            "<br/> &nbsp; > State:" + status +
            "<br/> &nbsp; > Users:"+ numberOfUsers +"]]>");
					out.println("</cell>");
					out.println("</row>");
			}
		}else{
		 	out.println("<row id='0'>");
				out.println("<cell>");
				out.println("<![CDATA[<center>&nbsp;<i>No roles found for '"+filterValue+"'.</i></center>]]>");
				out.println("</cell>");
				out.println("</row>");
		}
	}
	catch (Exception ex) {
        ex.printStackTrace();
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
