<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.ContractSyndication" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    String output = "-4|Unknown error.";
    Contract contract = (Contract) session.getAttribute(Contract.class.getName());
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    ContractResource contractResource = ConsoleApplicationCore.getInstance().getContractResource();
    try {
        Double commissionValue = Double.valueOf(request.getParameter("commissionValue"));
        String commissionType = request.getParameter("commissionType");
        Long inputId = Long.valueOf(request.getParameter("inputId"));
        Double inputPrice = Double.valueOf(request.getParameter("inputPrice"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        ContractSyndication contractSyndication = null;
        RestResponse<Long> registerResponse = null;
        RestResponse<String> deRegisterResponse = null;
        if(state) {
            //create a new entry
            registerResponse = contractResource.registerContractInput(inputId,inputPrice,commissionValue,commissionType,contract.getContractId(),currentUser.getUserId());
            if(registerResponse.isSuccess()) {
                output = "0|Success";
            }else{
                //some disaster at the db end
                output = "4|"+registerResponse.getMessage();
            }
        }else{
            deRegisterResponse = contractResource.deRegisterContractInput(inputId,contract.getContractId());
            if(deRegisterResponse.isSuccess()) {
                output = "0|Success";
            }else{
                //some disaster at the db end
                output = "4|"+deRegisterResponse.getMessage();
            }
        }
    }catch (Throwable ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
    }finally {
        out.print(output);
    }
%>