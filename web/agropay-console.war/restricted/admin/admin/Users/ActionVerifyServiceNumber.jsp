<%@ page import="com.mps.transfers.domain.business.SecurityController" %>
<%@ page import="com.mps.transfers.security.web.views.User" %>
<%@ page import="org.apache.commons.lang.WordUtils" %>


<%
    String output = "";

    try {
        long userId = new Long(request.getParameter("userId"));
        String serviceNumber = request.getParameter("serviceNumber");
        String currentNumber;
        serviceNumber = serviceNumber.trim();

        SecurityController securityController = SecurityController.getInstance();

        User user = securityController.getUserByServiceNumber(serviceNumber);
        if (user != null && user.getUserId() > 0) {
            currentNumber = user.getServiceNumber().trim();
            //Phone number is already assigned.
            //Check if assignee

            if (user.getUserId() == userId) {
                //Same number. Perform update.
                output = "0|Update.";
            } else {

                output = "2|<font color=\"red\">Service number belongs to " + WordUtils.capitalize(user.getUserNames()) + ". Click 'Reassign' to claim it.</font>";
            }
        } else {
            output = "0|Unassigned.";
        }
    } catch (Exception ex) {
        output = "1|<font color=\"red\">Internal server error.</font>";
        ex.printStackTrace();
    }

    out.print(output);
%>