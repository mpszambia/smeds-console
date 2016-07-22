<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>
<%

    String html = "0|";
    try {
        String productType = request.getParameter("productType");
        Long contractorId = Long.valueOf(request.getParameter("contractorId"));
        Long clientId = Long.valueOf(request.getParameter("clientId"));
        Long productId = Long.valueOf(request.getParameter("productId"));
        String contractDescription = request.getParameter("contractDescription");
        contractDescription = contractDescription.trim();
        String contractType = request.getParameter("contractType");
        Integer contractVolume = Integer.valueOf(request.getParameter("contractVolume"));
        String effectiveDate = request.getParameter("effectiveDate");
        Integer duration = Integer.valueOf(request.getParameter("duration"));
        Long createdBy = Long.valueOf(request.getParameter("createdBy"));

        RestResponse<Contract> restResponse = ConsoleApplicationCore.getInstance().getBusinessResource().registerContract(contractorId,clientId,productType,productId,contractDescription,contractType,contractVolume,effectiveDate,duration,createdBy);
        html = html+restResponse.getMessage();
    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|"+ex.getMessage();
    } finally{
        out.write(html);
    }

%>
