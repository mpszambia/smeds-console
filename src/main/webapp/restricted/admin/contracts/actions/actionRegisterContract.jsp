<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BusinessResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    String message = "";
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        BusinessResource businessResource = ConsoleApplicationCore.getInstance().getBusinessResource();
        String productType = request.getParameter("productType");
        Long commodityCatalogId = Long.valueOf(request.getParameter("commodityCatalogId"));
        Long contractorId = Long.valueOf(request.getParameter("contractorId"));
        Long clientId = Long.valueOf(request.getParameter("clientId"));
        Long serviceId = Long.valueOf(request.getParameter("productId"));
        String contractDescription =  request.getParameter("contractDescription");
        contractDescription = contractDescription.trim();
        String contractType = request.getParameter("contractType");
        Integer contractVolume = Integer.valueOf(request.getParameter("contractVolume"));
        Double unitPrice = Double.valueOf(request.getParameter("unitPrice"));
        String uom = request.getParameter("uom");
        String transactionType = request.getParameter("transactionType");
        String effectiveDate = request.getParameter("effectiveDate");
        Integer duration = Integer.valueOf(request.getParameter("duration"));
        Long createdBy = currentUser.getUserId();
        Boolean isSyndicated = Boolean.valueOf(request.getParameter("isSyndicated"));

        RestResponse<Contract> restResponse = businessResource.registerContract(contractorId, clientId, productType, serviceId, contractDescription, contractType, contractVolume, unitPrice, transactionType, effectiveDate, duration, isSyndicated, uom, createdBy);
        if(restResponse.isSuccess()){
            message = restResponse.getMessage();
        }
        html = html+message;
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|"+ex.getMessage();
    } finally{
        out.write(html);
    }

%>
