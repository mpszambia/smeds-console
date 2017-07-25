<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Beneficiary" %>
<%@ page import="com.ads.agropay.persistence.views.FinancialProductSubscription" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.mps.fis.core.dto.clients.LegalForm" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Role role = currentUser.getCurrentRole();


    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    FinancialProductResource financialProductResource = ConsoleApplicationCore.getInstance().getFinancialProductResource();
    List<FinancialProductSubscription> financialProductSubscriptions = null;
    Long serviceProvider = Long.valueOf(-1);
    if(role.getRoleType()== RoleType.ADMIN){
        financialProductSubscriptions = financialProductResource.getActiveSubscriptions().getPayload().getValues();
    }else{
        serviceProvider = currentUser.getOrganizationId();
        financialProductSubscriptions = financialProductResource.getActiveOrganizationSubscriptions(serviceProvider).getPayload().getValues();
    }

    String deliveryType = null;
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        long id,serviceId, productId,createdBy;
        int number = Integer.parseInt(posStart)+1;
        String prcnNumber, subscriberId, entityType,status;
        Boolean active = null;
        DateTime receiptDate;
        String contextPath = application.getContextPath();
        String img = null;


        out.println("<rows total_count='" + financialProductSubscriptions.size() + "' pos='" + posStart + "'>");


        for (FinancialProductSubscription financialProductSubscription : financialProductSubscriptions) {
            if (financialProductSubscription.isActive()) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + financialProductSubscription.getId() + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(financialProductSubscription.getServiceId());
            out.println("</cell>");
            out.println("<cell>");
            out.println(financialProductSubscription.getProductId());
            out.println("</cell>");
            if (financialProductSubscription.getLegalForm() == LegalForm.ENTITY) {
                out.println("<cell>");
                out.println(((Organization) financialProductSubscription.getSubscriber()).getOrganizationName());
                out.println("</cell>");
            }else if (financialProductSubscription.getLegalForm() == LegalForm.PERSON) {
                out.println("<cell>");
                out.println(((Beneficiary) financialProductSubscription.getSubscriber()).getDisplayName());
                out.println("</cell>");
            }
            out.println("<cell>");
            out.println(financialProductSubscription.getLegalForm().getValue());
            out.println("</cell>");

            out.println("<cell>");
            out.println(financialProductSubscription.getCreatedBy());
            out.println("</cell>");
            out.println("<cell>");
            out.println(financialProductSubscription.getStatus().getReadableValue());
            out.println("</cell>");

            out.println("<cell>");
            out.println(dateFormat.format(financialProductSubscription.getCreationTime()));
            out.println("</cell>");
            out.println("</row>");
            number++;
        }
        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
