<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.transfers.domain.business.interfaces.SecurityControllerInterface" %>
<%@ page import="com.mps.transfers.domain.model.persistence.DatabaseConnector" %>
<%@ page import="com.mps.transfers.security.web.views.Role" %>
<%@ page import="com.mps.transfers.spring.SpringApplicationContext" %>
<%@ page import="org.hibernate.Session" %>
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

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;


    // define variables from incoming columnValuesArray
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


    try {

        String countUsersByRoles = "select count(*) as numberOfUsers,roleid from user_roles " +
                "group by roleId";
        SecurityControllerInterface securityController = (SecurityControllerInterface) SpringApplicationContext.getApplicationContext().getBean("securityController");
        ArrayList<Role> allRoles = securityController.getRoles("", "");
        HashMap<Object, String> usersByRole = new HashMap<Object, String>();

        long roleId;
        String roleName;
        boolean isActive;
        String status;
        int numberOfUsers = 0;

        connection = DatabaseConnector.getConnection();
        statement = connection.createStatement();

        resultSet = statement.executeQuery(countUsersByRoles);
        while (resultSet.next()) {

            usersByRole.put(resultSet.getObject("roleId"), resultSet.getObject("numberOfUsers").toString());
        }

        out.write("<rows>");
        try {
            // Execute the query
            for (Role rol : allRoles) {
                roleId = rol.getRoleId();
                roleName = rol.getRoleName();
                isActive = rol.getActive();

                roleName = (roleName == null) ? "" : roleName;
                status = isActive ? "Active" : "Inactive";

                if (usersByRole.size() > 0) {
                    numberOfUsers = (usersByRole.get(rol.getRoleId()) == null) ? 0 : Integer.parseInt(usersByRole.get(rol.getRoleId()));
                }

                out.println("<row id='" + roleId + "'>");

                out.println("<cell>");
                out.println("<![CDATA[<b>" + roleName + "</b>" +
                        "<br/> &nbsp; > State:" + status +
                        "<br/> &nbsp; > Users:" + numberOfUsers + "]]>");
                out.println("</cell>");

                out.println("</row>");
            }
        } catch (Exception ex) {
            ex.printStackTrace();
        }
        out.write("</rows>");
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
