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
<%@ page import="com.ads.agropay.persistence.rest.resources.UserResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SubscriptionStatus" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Role role = currentUser.getRole();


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
    UserResource userResource = ConsoleApplicationCore.getInstance().getUserResource();
    List<FinancialProductSubscription> financialProductSubscriptions = null;
    Long serviceProvider = null;
    if(role.getRoleType()== RoleType.ADMIN){
        financialProductSubscriptions = financialProductResource.getActiveSubscriptions().getPayload().getValues();
    }else{
        serviceProvider = currentUser.getOrganizationId();
        financialProductSubscriptions = financialProductResource.getActiveOrganizationSubscriptions(serviceProvider).getPayload().getValues();
    }
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        long id,serviceId, productId, subscriberId;
        String amount = "0.00";
        int number = Integer.parseInt(posStart)+1;
        LegalForm legalForm = null;
        String subscriberName = "-", entityType;
        String contextPath = application.getContextPath();
        String img = null;
        Organization organization = null;
        Location registrationLocation = null;
        Beneficiary beneficiary = null;
        out.println("<rows total_count='" + financialProductSubscriptions.size() + "' pos='" + posStart + "'>");
        FinancialProduct financialProduct = null;
        SubscriptionStatus status = null;
        User createdBy = null;
        for (FinancialProductSubscription financialProductSubscription : financialProductSubscriptions) {
            financialProduct = financialProductSubscription.getFinancialProduct();
            subscriberId =  financialProductSubscription.getSubscriberId();
            registrationLocation = financialProductSubscription.getSubscriptionLocation();
            legalForm = LegalForm.resolve(financialProductSubscription.getLegalFormInt());
            createdBy = userResource.getUserById(financialProductSubscription.getCreatedBy());
            status = SubscriptionStatus.resolve(financialProductSubscription.getStatus());
            amount = CurrencyFormatter.format(financialProductSubscription.getAmount(),true);
            if (legalForm == LegalForm.ENTITY) {
                RestResponse<Organization> restResponse = organizationResource.getOrganizationById(subscriberId);
                if (restResponse.isSuccess()){
                    organization = restResponse.getPayload();
                    subscriberName = organization.getOrganizationName();
                }
            }else if (legalForm == LegalForm.PERSON) {
                RestResponse<Beneficiary> restResponse = beneficiaryResource.getFarmerById(subscriberId);
                if (restResponse.isSuccess()){
                    beneficiary = restResponse.getPayload();
                    subscriberName = beneficiary.getDisplayName();
                }
            }

            if (status == SubscriptionStatus.REGISTERED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            } else if(status == SubscriptionStatus.PENDING_DISBURSEMENT){
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            } else{
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }
            out.println("<row id='" + financialProductSubscription.getId() + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(financialProduct.getProductName());
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+amount);
            out.println("</cell>");
            out.println("<cell>");
            out.println(subscriberName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(registrationLocation.getLocationName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(createdBy.getFullName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(financialProductSubscription.getCreationTime()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(SubscriptionStatus.resolve(financialProductSubscription.getStatus()).getReadableValue());
            out.println("</cell>");
            out.println("</row>");
            number++;
        }
        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }


%>
