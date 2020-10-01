<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.clients.LegalForm" %>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroFinResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.BeneficiaryResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.TransactionPlatform" %>
<%@ page contentType="text/html" %>
<%

  String html = "0|";
  try {
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    RestResponse<Long> restResponse = null;
    Long farmerId = Long.valueOf(request.getParameter("farmerId"));
    String mobile = request.getParameter("mobile");
    BeneficiaryResource beneficiaryResource = ConsoleApplicationCore.getInstance().getBeneficiaryResource();
    AgroFinResource agroFinResource = ConsoleApplicationCore.getInstance().getAgroFinResource();
    restResponse = beneficiaryResource.registerBankAccount(farmerId, TransactionPlatform.AGROPAY.getType());
      if(restResponse.isSuccess()) {
          int client = restResponse.getPayload().intValue();
          agroFinResource.openAgrofinSavingsAccount(client, mobile,LegalForm.PERSON.getValue(),TransactionPlatform.AGROPAY.getType());
      }
    html = html+restResponse.getMessage();
  } catch (Exception ex) {
    ex.printStackTrace();
    html = "-1|"+ex.getMessage();
  } finally{
    out.write(html);
  }

%>
