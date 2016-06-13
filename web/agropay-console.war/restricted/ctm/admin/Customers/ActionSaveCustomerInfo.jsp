<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Customer" %>
<%@ page contentType="text/html" %>

<%@ page contentType="text/html" %>
<%
    try {


        String customerName = request.getParameter("customerName");
        String priority = request.getParameter("priority");
        String id = request.getParameter("id");

        Customer customer = ConsoleApplicationCore.getInstance().getCustomer(Long.parseLong(id));
        customerName = customerName.trim();
        customer.setCustomerName(customerName);
        customer.setPriority(Integer.parseInt(priority));
        ConsoleApplicationCore.getInstance().getCustomerResource().update(customer);


    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>
