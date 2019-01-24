<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ProductionAssetResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.ProductionAsset" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductionAssetType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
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

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        ProductionAssetResource productionAssetResource = ConsoleApplicationCore.getInstance().getProductionAssetResource();
        String assetName = request.getParameter("assetName");
        String uom = request.getParameter("uom");
        String productionType = request.getParameter("productionType");

        ProductionAsset productionAsset = new ProductionAsset();
        productionAsset.setActive(true);
        productionAsset.setAssetName(assetName);
        productionAsset.setAssetUom(ServicesTypeUOM.resolve(uom));
        productionAsset.setProductionAssetType(ProductionAssetType.resolve(productionType));

        RestResponse<Long> creationResponse = productionAssetResource.create(productionAsset);
        if (creationResponse.isSuccess()) {
            //create a new entry business link entry
            output = "0|Success";
        } else {
            //some disaster at the db end
            output = "4|" + creationResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>