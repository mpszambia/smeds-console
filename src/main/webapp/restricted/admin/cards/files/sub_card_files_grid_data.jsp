<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.agrofin.connector.core.dto.clients.LegalForm" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%--<%@ page import="com.ads.agropay.agrofin.connector.core.dto.clients.LegalForm" %>--%>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Role role = currentUser.getRole();

    BeneficiaryCard beneficiaryCard = (BeneficiaryCard) session.getAttribute(BeneficiaryCard.class.getName());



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
    OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
    BeneficiaryResource beneficiaryResource = ConsoleApplicationCore.getInstance().getBeneficiaryResource();
    List<FinancialProductSubscription> financialProductSubscriptions = null;
    Long serviceProvider = null;
    if (role.getRoleType() == RoleType.ADMIN) {
        financialProductSubscriptions = financialProductResource.getActiveSubscriptions().getPayload().getValues();
    } else {
        serviceProvider = currentUser.getOrganizationId();
        financialProductSubscriptions = financialProductResource.getActiveOrganizationSubscriptions(serviceProvider).getPayload().getValues();
    }
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        long id, serviceId, productId, createdBy, subscriberId;
        int number = Integer.parseInt(posStart) + 1;
        LegalForm legalForm = null;
        String subscriberName = "-", entityType, status;
        String contextPath = application.getContextPath();
        String img = null;
        Organization organization = null;
        Location registrationLocation = null;
        Beneficiary beneficiary = null;
        out.println("<rows total_count='" + financialProductSubscriptions.size() + "' pos='" + posStart + "'>");
        FinancialProduct financialProduct = null;
        for (FinancialProductSubscription financialProductSubscription : financialProductSubscriptions) {
            financialProduct = financialProductSubscription.getFinancialProduct();
            subscriberId = financialProductSubscription.getSubscriberId();
            registrationLocation = financialProductSubscription.getSubscriptionLocation();
            legalForm = financialProductSubscription.getLegalForm();
            System.out.println("legalForm ==> " + legalForm);
            if (legalForm == LegalForm.ENTITY) {
                RestResponse<Organization> restResponse = organizationResource.getOrganizationById(subscriberId);
                if (restResponse.isSuccess()) {
                    organization = restResponse.getPayload();
                    subscriberName = organization.getOrganizationName();
                }
            } else if (legalForm == LegalForm.PERSON) {
                RestResponse<Beneficiary> restResponse = beneficiaryResource.getFarmerById(subscriberId);
                if (restResponse.isSuccess()) {
                    beneficiary = restResponse.getPayload();
                    subscriberName = beneficiary.getDisplayName();
                }
            }
            System.out.println("subscriberName ==> " + subscriberName);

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
            out.println(subscriberName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(registrationLocation.getLocationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(financialProduct.getProductName());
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
