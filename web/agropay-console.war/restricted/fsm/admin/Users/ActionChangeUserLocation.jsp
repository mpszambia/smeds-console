<%@ page import="com.mps.transfers.domain.business.FundsController" %>
<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>

<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Mar 15, 2011
  Time: 2:03:06 PM
  To change this template use File | Settings | File Templates.
--%>

<%

    try {

        SecurityController securityController = SecurityController.getInstance();

        Long newLocationId = Long.valueOf(request.getParameter("newLocationId"));
        Long userId = Long.valueOf(request.getParameter("userId"));
        Boolean disableMobileAccess = Boolean.valueOf(request.getParameter("disableMobileAccess"));

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        User user = securityController.getUserById(userId);
        if (user != null) {

            user.setLocationId(newLocationId);
            System.out.println("***** disableMobileAccess = " + disableMobileAccess);
            if (disableMobileAccess) {
                user.setMobileEnabled(false);
            }

            securityController.updateUser(user);

            if (user.isAssignedConsultant()) {
                FundsController.getInstance().createCashBox(user, currentUser.getUserId());
            }
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>