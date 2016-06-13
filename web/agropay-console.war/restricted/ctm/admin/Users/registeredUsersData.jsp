<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>

<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="org.apache.cxf.common.util.StringUtils" %>
<%@ page import="java.util.List" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
    List<User> users = ConsoleApplicationCore.getInstance().getUserResource().getAllUsers();
    String userId = "";
    String status = "";
    String firstName = "";
    String lastName = "";
    String userName = "";
    int totalCount = users.size();
    int posStart = 0;
    boolean isLocked = true;
    boolean isActive = false;

    out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

    for (User user : users) {
        userId = String.valueOf(user.getUserId());
        firstName = user.getFirstName();
        lastName = user.getLastName();
        userName = user.getUserName();
        isActive = user.isAccountEnabled();
        isLocked = user.isAccountLocked();

        firstName = (firstName == null) ? "" : firstName;
        lastName = (lastName == null) ? "" : lastName;
        userName = (userName == null) ? "" : userName;

        out.println("<row id='" + userId + "' bgcolor=\"red\">");
        out.println("<cell>");

        out.println("<![CDATA[<b>" + StringUtils.capitalize(lastName + ", " + firstName) +
                "</b></br> &nbsp; > Username: " + userName + "]]>");

        out.println("</cell>");

        out.println("</row>");
    }
    out.write("</rows>");
%>
