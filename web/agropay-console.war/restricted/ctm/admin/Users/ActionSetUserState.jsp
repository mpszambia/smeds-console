<%@ page import="com.mps.transfers.domain.business.FundsController" %>
<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<sql:setDataSource dataSource="jdbc/ads"/>

<sql:update>
    update users set active = ? where userId = ?
    <sql:param value="${param.state}"/>
    <sql:param value="${param.id}"/>
</sql:update>

<%

    try {

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        Long userId = Long.valueOf(request.getParameter("id"));
        User user = SecurityController.getInstance().getUserById(userId);
        if (user != null) {
            if (!user.isActive()) {
                if (user.isAssignedConsultant()) {
                    FundsController.getInstance().deactivateCashBox(user.getUserId(), currentUser);
                }
            } else {
                FundsController.getInstance().createCashBox(user, currentUser.getUserId());
            }
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>

<script>
    parent.reloadUser(${param.id});
    //    parent.progressOff();
</script>