<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ProductionAssetResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.ProductionAssetAttribute" %>
<%@ page import="com.ads.agropay.persistence.views.ProductionAssetType" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.AttributeType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.Measurement" %>
<%@ page import="com.ads.agropay.persistence.views.enums.MeasurementValue" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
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
    //System.out.println("Monkey Goat => Action register asset type");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    try {
        ProductionAssetResource productionAssetResource = ConsoleApplicationCore.getInstance().getProductionAssetResource();


        String assetTypeName = request.getParameter("assetTypeName");
        String uom = request.getParameter("uom");
        String datatype = null;
        String measurement = null;
        String attributes;
        attributes  = request.getParameter("attributes");

        String[] values = attributes.split("\\|");
        String[] components = null;
        String attributeName = null;
        AttributeType attributeType = null;

        List<ProductionAssetAttribute> productionAssetAttributeList = new ArrayList<>();
        ProductionAssetAttribute productionAssetAttribute = null;
        for (String value : values) {
            if (value != null) {
                components = value.split("@");
                if (components.length > 1) {
                    attributeName = components[0];
                    attributeType = AttributeType.resolve(components[1]);
                    if(components.length>2) {
                        datatype = components[2];
                    }else{
                        datatype = "";
                    }
                    if(components.length>3){
                        measurement = components[3];
                    }else{
                       measurement = "";
                    }
                    productionAssetAttribute = new ProductionAssetAttribute();
                    productionAssetAttribute.setAttributeName(attributeName);
                    productionAssetAttribute.setAttributeType(attributeType);
                    productionAssetAttribute.setDataType(datatype);
                    productionAssetAttribute.setAttributeUom(Measurement.resolve(measurement));
                    productionAssetAttribute.setAttributeValue("");
                    productionAssetAttribute.setSelectedAttributeUom(MeasurementValue.UNKNOWN);
                    productionAssetAttributeList.add(productionAssetAttribute);
                }
            }
        }

        ProductionAssetType productionAssetType = new ProductionAssetType();
        productionAssetType.setActive(true);
        productionAssetType.setAssetTypeName(assetTypeName);
        productionAssetType.setAssetUom(ServicesTypeUOM.resolve(uom));
        productionAssetType.setAttributes(productionAssetAttributeList);
        productionAssetType.setCreatedBy(currentUser.getCreatedBy());

        RestResponse<Long> creationResponse = null;
        creationResponse = productionAssetResource.createType(productionAssetType);
        if(creationResponse!=null) {
            if (creationResponse.isSuccess()) {
                //create a new entry business link entry
                output = "0|Success";
            } else {
                //some disaster at the db end
                output = "4|" + creationResponse.getMessage();
            }
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);


%>

