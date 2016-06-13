<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<sql:setDataSource dataSource="jdbc/ads"/>

<%

    try {

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        Long userId = Long.valueOf(request.getParameter("id"));
        int state = Integer.parseInt(request.getParameter("state"));

        boolean enableAccess = (state == 1 ? true : false);

        System.out.println("******************* MOBILE ACCESS ********");
        System.out.println("*** enableAccess = " + enableAccess);
        System.out.println("*** param.state = " + request.getParameter("state"));
        System.out.println("**** client = " + userId);
        System.out.println("**** Agent = " + currentUser.getUserId());

        SecurityController.getInstance().setMobileAccess(userId, enableAccess, currentUser.getUserId());

    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>

<script>
    parent.reloadUser(${param.id});
    //    parent.progressOff();
</script>