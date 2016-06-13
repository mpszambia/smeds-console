<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import=" com.ads.rda.bridgeflow.persistence.artefacts.security.Role" %>
<%@ page import="java.util.List" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
    List<Role> allRoles = ConsoleApplicationCore.getInstance().getRoles(true);

    long userId = 0;
    long numberOfUsers = 0;
    String status = "";
    String roleName = "";
    String roleCode = "";
    String userName = "";
    boolean isActive = false;
    int totalCount = allRoles.size();
    int posStart = 0;

    // define variables from incoming columnValuesArray
    out.write("<rows>");
    // Execute the query
    for (Role rol : allRoles) {
        roleCode = rol.getRoleCode();
        isActive = rol.isActive();
        roleName = rol.getRoleName();
        roleCode = (roleCode == null) ? "" : roleCode;
        status = isActive ? "Active" : "Inactive";
        out.println("<row id='" + roleCode + "'>");
        out.println("<cell>");
        out.println("<![CDATA[<b>" + roleName + "</b>" +
                "<br/> &nbsp; > Status: " + status +
                "<br/> &nbsp; > Users: " + numberOfUsers + "]]>");
        out.println("</cell>");
        out.println("</row>");
    }
    out.write("</rows>");
%>
