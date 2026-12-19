<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FinancialProductResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.FinancialProduct" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.FinancialProductType" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<%
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        Long agrofinProductId = Long.valueOf(request.getParameter("agrofinProductId"));
        String type = "";
        Long serviceProvider = Long.valueOf(request.getParameter("serviceProvider"));
        String providerServiceName = request.getParameter("providerServiceName");
        String providerServiceShortName = request.getParameter("providerServiceShortName");
        Long providerServiceId = Long.valueOf(request.getParameter("providerServiceId"));

        FinancialProduct financialProduct = new FinancialProduct();
        financialProduct.setAgroFinProductId(agrofinProductId);
        financialProduct.setProviderId(serviceProvider);
        financialProduct.setFinancialProductType(FinancialProductType.resolve(type));
        financialProduct.setProviderProductId(providerServiceId);
        financialProduct.setProductName(providerServiceName);
        financialProduct.setProductShortName(providerServiceShortName);
        financialProduct.setInternalContractId((long) -1);
        financialProduct.setInterestRate(0D);
        financialProduct.setDuration("0 Weeks");
        financialProduct.setNumberOfPayments(1);
        financialProduct.setActive(true);
        financialProduct.setCreatedBy(currentUser.getUserId());

        FinancialProductResource financialProductResource = ConsoleApplicationCore.getInstance().getFinancialProductResource();

        RestResponse<Long> restResponse = financialProductResource.create(financialProduct);
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
        } else {
            output = "1|" + restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-1|" + ex.getMessage();
    }
    out.print(output);
%>
