<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Aug 16, 2010
  Time: 10:52:25 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.StoreCustomerResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.StoreCustomerXRef" %>
<%@ page contentType="text/html" %>
<%

  String code = "-1|";
  String message = "";
  try {
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    RestResponse<Long> restResponse = null;
    RestResponse<Boolean> deregisterResponse = null;
    Long farmerId = Long.valueOf(request.getParameter("farmerId"));
    boolean checked = Boolean.valueOf(request.getParameter("checked"));
    StoreCustomerResource storeCustomerResource = ConsoleApplicationCore.getInstance().getStoreCustomerResource();
    StoreCustomerXRef storeCustomerXRef = new StoreCustomerXRef();
    storeCustomerXRef.setFarmerId(farmerId);
    storeCustomerXRef.setCreatedBy(currentUser.getUserId());
    if(checked) {
      restResponse = storeCustomerResource.registerStoreCustomer(storeCustomerXRef);
      message = restResponse.getMessage();
      code= restResponse.isSuccess()?"0|":"4|";
    }else{
      deregisterResponse = storeCustomerResource.deRegisterStoreCustomer(farmerId);
      message = deregisterResponse.getMessage();
      code= deregisterResponse.isSuccess()?"0|":"4|";
    }
    code = code+message;
  } catch (Exception ex) {
    ex.printStackTrace();
    message = ex.getMessage();
  } finally{
    code = code+message;
    out.write(code);
  }

%>
