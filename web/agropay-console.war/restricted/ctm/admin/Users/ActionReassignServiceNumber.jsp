<%@ page import="com.mps.transfers.TransfersControllerServlet" %>
<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.domain.model.views.MobilePhoneNumber" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>


<%
    String output = "";

    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        long userId = new Long(request.getParameter("userId"));
        String serviceNumber = request.getParameter("serviceNumber");
        serviceNumber = serviceNumber.trim();

        SecurityController securityController = SecurityController.getInstance();
        User serviceNumberOwner = securityController.getUserByServiceNumber(serviceNumber);
        if (serviceNumberOwner != null && serviceNumberOwner.getUserId() > 0) {

            serviceNumberOwner.setServiceNumber(MobilePhoneNumber.NO_PHONE_NUMBER_FILLER + "_" + System.currentTimeMillis());

            securityController.updateUser(serviceNumberOwner);

            User user = securityController.getUserById(userId);

            if (user != null && user.getUserId() > 0) {

                if (serviceNumber.length() == 10) {
                    //internationalize the number
                    serviceNumber = TransfersControllerServlet.InternationalCode + serviceNumber;
                } else if (serviceNumber.length() == 12) {
                    serviceNumber = "+" + serviceNumber;
                }

                user.setServiceNumber(serviceNumber);
                securityController.updateUser(user);

                output = "<font color=\"green\">Updated.</font>";

            } else {
                output = "<font color=\"red\">Could not resolve user.</font>";
            }

        } else {
            output = "<font color=\"red\">Could not resolve owner.</font>";
        }
    } catch (Exception ex) {
        output = "<font color=\"red\">Internal server error.</font>";
        ex.printStackTrace();
    }

    out.print(output);

%>

