<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SchemeResource" %>
<%@ page import="com.ads.agropay.persistence.views.*" %>
<%@ page import="com.ads.agropay.persistence.views.enums.SchemeType" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    // define variables from incoming values
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    SchemeResource schemeResource =  ConsoleApplicationCore.getInstance().getSchemeResource();
    List<SchemeConfigurationXRef> schemeConfigurationXRefs = new ArrayList<>();
    List<SchemeConfiguration> schemeConfigurations = schemeResource.getSchemeConfigurations().getPayload().getValues();
    RestResponse<DataTransferList<SchemeConfigurationXRef>> restResponse =    schemeResource.getConfigurationForScheme(scheme.getSchemeId());
    if(restResponse!=null){
        if(restResponse.isSuccess()){
            schemeConfigurationXRefs = restResponse.getPayload().getValues();
        }

    }
    boolean checked = false;
    try {
        out.println("<items>");
        /*Start the modules here*/
        for (SchemeConfiguration schemeConfiguration : schemeConfigurations) {
            if (schemeConfiguration.isActive()) {
                checked = false;
                for (SchemeConfigurationXRef schemeConfigurationXRef : schemeConfigurationXRefs) {
                    //is this module in the permissions already
                    if (schemeConfigurationXRef.getConfigId() == schemeConfiguration.getConfigId()) {
                        checked = true;
                        break;
                    }
                }
                out.println("<item type=\"block\" inputWidth=\"500\" >");
                out.println("<item type=\"checkbox\" checked=\"" + checked + "\" name=\"configId@" + schemeConfiguration.getConfigId()+"\" position=\"label-right\" labelWidth=\"auto\" label=\"  " + schemeConfiguration.getConfigDescription() + "\"/>");
                out.println("</item>");
            }
        }
        /*New column*/
        out.println("<item type=\"newcolumn\" />");
        out.println("<item type=\"block\" inputWidth=\"500\" >");
        out.println("<item type=\"checkbox\" checked=\"" + scheme.isCommodityPurchaseScheme() + "\" name=\"type@" + SchemeType.COMMODITY_PURCHASE.getType() +"\" position=\"label-right\" labelWidth=\"auto\"  label=\"" + SchemeType.COMMODITY_PURCHASE.getReadableValue() +"\"/>");
        out.println("</item>");
        out.println("<item type=\"block\" inputWidth=\"500\" >");
        out.println("<item type=\"checkbox\" checked=\"" + scheme.isInputPurchaseScheme() + "\" name=\"type@" + SchemeType.INPUT_PURCHASE.getType()+"\" position=\"label-right\" labelWidth=\"auto\" label=\""+SchemeType.INPUT_PURCHASE.getReadableValue()+"\"/>");
        out.println("</item>");
        out.println("<item type=\"block\" inputWidth=\"500\" >");
        out.println("<item type=\"checkbox\" checked=\"" + scheme.isInputAllocationScheme() + "\" name=\"type@" + SchemeType.INPUT_ALLOCATION.getType() +"\" position=\"label-right\" labelWidth=\"auto\" label=\"  " + SchemeType.INPUT_ALLOCATION .getReadableValue() + "\"/>");
        out.println("</item>");
        out.println("<item type=\"block\" inputWidth=\"500\" >");
        out.println("<item type=\"checkbox\" checked=\"" + scheme.isCreditScheme() + "\" name=\"type@" + SchemeType.CREDIT_SCHEME.getType() +"\" position=\"label-right\" labelWidth=\"auto\" label=\"  " + SchemeType.CREDIT_SCHEME.getReadableValue() + "\"/>");
        out.println("</item>");
        out.println("<item type=\"block\" inputWidth=\"500\" >");
        out.println("<item type=\"checkbox\" checked=\"" + scheme.isOutGrower() + "\" name=\"type@" + SchemeType.OUT_GROWER.getType() +"\" position=\"label-right\" labelWidth=\"auto\" label=\"  " + SchemeType.OUT_GROWER.getReadableValue() + "\"/>");
        out.println("</item>");
        out.write("</items>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
