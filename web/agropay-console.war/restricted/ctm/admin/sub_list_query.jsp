<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.mps.transfers.security.web.views.User" %>


<%

    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");


    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
//    boolean isCentralRole = currentUser.isAdminUser();
//    if(!isCentralRole){//not a central role, restrict view of transfers to just user's location
//
//    }


//    out.println("<rows total_count='" + count + "' pos='" + posStart + "'>");
    out.write("<rows>");

    if (currentUser.isAdminUser() || currentUser.getCurrentRole().isCentralRole()) {
        out.println("<row id='manageusers'>");
        out.println("<cell>");
        out.println("Manage users");
        out.println("</cell>");
        out.println("</row>");
    }
    if (currentUser.isAdminUser()) {
        out.println("<row id='manageRoles'>");
        out.println("<cell>");
        out.println("Manage Roles");
        out.println("</cell>");
        out.println("</row>");
    }
    out.println("<row id='manageLocations'>");
    out.println("<cell>");
    out.println("Manage Places");
    out.println("</cell>");
    out.println("</row>");

    if (currentUser.isAdminUser()) {
        out.println("<row id='viewTransfers'>");
        out.println("<cell>");
        out.println("View registration");
        out.println("</cell>");
        out.println("</row>");

        out.println("<row id='viewReports'>");
        out.println("<cell>");
        out.println("View Reports");
        out.println("</cell>");
        out.println("</row>");

        out.println("<row id='viewFeeBands'>");
        out.println("<cell>");
        out.println("View Fee Bands");
        out.println("</cell>");
        out.println("</row>");
    }

    if (currentUser.isAdminUser() || currentUser.isFinanceUser()) {
        out.println("<row id='manageLocationVaults'>");
        out.println("<cell>");
        out.println("Manage Location Vaults");
        out.println("</cell>");
        out.println("</row>");
    }
    out.write("</rows>");

%>
