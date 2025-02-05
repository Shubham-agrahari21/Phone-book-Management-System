<%@page import="com.entity.User"%>
<%@page import="com.conn.DbConnect"%>
<%@page import="java.sql.Connection"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
<%@include file="component/allCss.jsp" %>
<style type="text/css">
.back-img{
background: url("img/imresizer-1733583396353.jpg");
width: 100%;
height: 85vh;
background-repeat: no-repeat;
background-size: cover;
width: 100%
}
</style>
</head>
<body>

      <%@include file="component/navabr.jsp" %>
   
    
     
  <div class="container-fluid back-img text-center text-success">
   <h1></h1>
  </div>
  
 <%@include file ="component/footer.jsp" %> 
</body>
</html>