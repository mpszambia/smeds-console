<%@ page import="com.mps.transfers.domain.business.AddressController" %>
<%@ page import="com.mps.transfers.domain.business.FundsController" %>
<%@ page import="com.mps.transfers.domain.model.views.CashBox" %>
<%@ page import="com.mps.transfers.security.web.views.Location" %>

<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Mar 14, 2011
  Time: 3:37:14 PM
  To change this template use File | Settings | File Templates.
--%>


<%
    Long consultantId = new Long(request.getParameter("consultantId"));
    Long locationId = new Long(request.getParameter("locationId"));

    try {

        AddressController addressController = AddressController.getInstance();
        FundsController fundsController = FundsController.getInstance();

        Boolean canRelocate = true;

        Location location = addressController.getLocationById(locationId);
        if (location.isDecentralized()) {
            CashBox cashBox = fundsController.getCashBoxByOwnerId(consultantId);

            if (cashBox == null || cashBox.getAvailableCash() == 0)
                canRelocate = true;
            else if (cashBox.getAvailableCash() > 0) {

                canRelocate = false;
            }
        }
        out.print(canRelocate);
    } catch (Exception ex) {
        ex.printStackTrace();
    }

%>