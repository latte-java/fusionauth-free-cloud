module org.lattejava.fafc.fusionauth_free_cloud.tests {
  requires org.lattejava.fafc.fusionauth_free_cloud;
  requires org.lattejava.http;
  requires org.lattejava.web;
  requires org.testng;

  opens org.lattejava.fafc.fusionauth_free_cloud.tests to org.testng;
}
