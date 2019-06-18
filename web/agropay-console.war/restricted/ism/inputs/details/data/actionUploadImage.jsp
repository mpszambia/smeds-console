<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore,com.ads.agropay.persistence.rest.resources.FileResource, com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.AgroPayImage" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.dto.FileUploadForm" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ImageType" %>
<%@ page import="org.apache.commons.fileupload.FileItem" %>
<%@ page import="org.apache.commons.fileupload.disk.DiskFileItemFactory" %>
<%@ page import="org.apache.commons.fileupload.servlet.ServletFileUpload" %>
<%@ page import="java.io.File" %>
<%@ page import="java.io.InputStream" %>
<%@ page import="java.net.URL" %>
<%@ page import="java.util.Arrays" %>
<%@ page import="java.util.Iterator" %>
<%@ page import="java.util.List" %>

<%
    File file ;
    int maxFileSize = 5000 * 1024;
    int maxMemSize = 5000 * 1024;
    //String filePath = FileResource.IMAGES_FOLDER;
    String filePath = System.getProperty("jboss.server.temp.dir");
    URL location =  ConsoleApplicationCore.getInstance().getAgroPayPersistenceURL();
    final String URL = "/resources/files/upload/image";

    String contentType = request.getContentType();
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    long userId = currentUser.getUserId();
    if ((contentType.contains("multipart/form-data"))) {

        DiskFileItemFactory factory = new DiskFileItemFactory();
        factory.setSizeThreshold(maxMemSize);
        factory.setRepository(new File(filePath));
        ServletFileUpload upload = new ServletFileUpload(factory);
        upload.setSizeMax( maxFileSize );
        try{
            List fileItems = upload.parseRequest(request);
            Iterator i = fileItems.iterator();
            FileItem fileItem = null;
            while ( i.hasNext () ) {
                fileItem = (FileItem)i.next();
                if ( !fileItem.isFormField () )  {
                    String fileName = fileItem.getName();
                    long sizeInBytes = fileItem.getSize();
                    System.out.println("sizeInBytes = " + sizeInBytes);
                    System.out.println("fileName = " + fileName);
                    System.out.println("userId = " + userId);
                    out.println("Uploaded Filename is: "+ fileName + "<br>");
                    byte[] fileData = new byte[(int) sizeInBytes];
                    file = new File( filePath + fileName) ;
                    fileItem.write( file ) ;
                    InputStream fis = fileItem.getInputStream();
                    fis.read(fileData);
                    fis.close();

                    System.out.println("fileData = " + Arrays.toString(fileData));

                    FileResource fileResource = ConsoleApplicationCore.getInstance().getFileResource();
                    FileUploadForm fileUploadForm = new FileUploadForm();

                    fileUploadForm.setCreatedBy(userId);
                    fileUploadForm.setEntityId(userId);
                    fileUploadForm.setData(fileData);
                    fileUploadForm.setFileName(fileName);
                    fileUploadForm.setImageType(ImageType.PRODUCT.getType());

                    RestResponse<AgroPayImage> restResponse = fileResource.uploadFile(fileUploadForm);
                    AgroPayImage agroPayImage = restResponse.getPayload();
                    System.out.println("agroPayImage.toXML() ==> " + agroPayImage.toXML());
                }
            }


        }catch(Exception ex) {
            System.out.println(ex);
        }
    }else{
        out.println(" No file was picked");

    }
%>