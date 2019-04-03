<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BankBranchResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.TownResource" %>
<%@ page import="com.ads.agropay.persistence.views.BankBranch" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.Town" %>
<%@ page import="java.util.Objects" %>
<%@ page contentType="text/html" %>

<%@ page contentType="text/html" %>
<%
    String output = "4|No action taken.";
    try {
        boolean success = false;
        String action = request.getParameter("action");
        Long branchId = Long.valueOf(request.getParameter("branchId"));
        String branchName = request.getParameter("branchName");
        Long townId = Long.valueOf(request.getParameter("townId"));
        Boolean state = Boolean.valueOf(request.getParameter("state"));
        BankBranchResource bankBranchResource = ConsoleApplicationCore.getInstance().getBankBranchResource();
        TownResource townResource = ConsoleApplicationCore.getInstance().getTownResource();
        if(Objects.equals(action, "update")){
            BankBranch bankBranch = bankBranchResource.getById(branchId).getPayload();
            Town town = townResource.getTownById(townId).getPayload();
            bankBranch.setTown(town);
            bankBranch.setBranchName(branchName);
            RestResponse<Long> restResponse = bankBranchResource.update(branchId,branchName,townId,state);
            if (restResponse.isSuccess()) {
                output = "0|Updated.";
            } else {
                output = "4|" + restResponse.getMessage();
            }
        }else{

        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);
%>
