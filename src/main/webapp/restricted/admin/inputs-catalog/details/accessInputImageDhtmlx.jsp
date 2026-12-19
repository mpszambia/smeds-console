<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.FileResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.AgroPayImage" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.dto.FileUploadForm" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ImageType" %>
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>

<util:noCache/>
<sql:setDataSource dataSource="jdbc/ads"/>

<%
    long locationId = -1;
    String output = "0|";
    try {
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        Input input = (Input) session.getAttribute(Input.class.getName());
        String imageType = ImageType.INPUT.getType();
        String action = request.getParameter("action");
        Long inputId = input.getInputId();
        RestResponse<AgroPayImage> restResponse = new RestResponse<AgroPayImage>();
        FileResource fileResource = ConsoleApplicationCore.getInstance().getFileResource();
        System.out.println("action = " + action);
        if(action.equals("loadImage")){
            jakarta.ws.rs.core.Response responseRs = fileResource.downLoadImage(inputId,imageType);
            Object entity = responseRs.getEntity();
            System.out.println("entity.getClass().getName() = " + entity.getClass().getName());
        }else if(action.equals("uploadImage")) {
            String fileData = request.getParameter("file");
            FileUploadForm fileUploadForm = new FileUploadForm();
            fileUploadForm.setCreatedBy(currentUser.getCreatedBy());
            fileUploadForm.setEntityId(inputId);
            fileUploadForm.setImageType(ImageType.resolve(imageType).getType());
            fileUploadForm.setData(fileData.getBytes());
            restResponse = fileResource.uploadFile(fileUploadForm);
        }

        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getMessage();
            //New location has been created. Initiate other artefacts that may go along with it for location

        } else {
            output = "1|" + restResponse.getMessage();
        }
    } catch (Exception ex) {
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);


%>
