<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>

<%

    String serviceNumber = request.getParameter("serviceNumber");
    String userId = request.getParameter("userId");
    String serviceNumberOutput = "";
    try {
        SecurityController securityController = SecurityController.getInstance();
        User user;

        serviceNumber = serviceNumber.trim();
        serviceNumber = (serviceNumber.contains("+") ? serviceNumber : "+" + serviceNumber);
        String constraints = " WHERE serviceNumber = '" + serviceNumber + "' AND userId <> " + userId + " AND active = true AND latest = true ";
        user = securityController.getUserByConstraints(constraints);

        if (user != null && user.getUserId() > 0) {
            serviceNumberOutput = "true*" + user.getFirstName() + " " + user.getLastName();
        } else {
            serviceNumberOutput = "false*noname";
        }

    } catch (Exception ex) {
        ex.printStackTrace();
    }
    System.out.println("***** serviceNumberOutput = " + serviceNumberOutput);
    out.print(serviceNumberOutput);

%>