abstract class Routes {
  static const splash = '/';
  static const langeSelection = '/lange_selection';
  static const login = '/login';

  static const singup = '/signup';
  static const registrationPending = '/registration_pending';

  //shared
  static const pickLocation = '/pick_location';

  //forgot password
  static const forgotPassword = '/forgot_password_view';
  static const forgotPasswordOtp = '/forgot_password_otp_view';
  static const resetPassword = '/reset_password_view';

  //dashboard
  static const dashboard = '/dashboard_view';
  static const scanQr = '/scan_qr_view';
  static const custDetails = '/cust_details_view';
  static const selectService = '/select_service_view';
  static const confirmationScreen = '/confirmation_screen_view';
  static const addserice = '/add_service_view';
  static const allservices = '/all_services_view';
  static const paymentScreen = '/payment_screen_view';
  static const changePassword = '/change_password_view';
  static const personalDetails = '/personal_details_view';
  static const langchange = '/language_change_view';
  static const deleteAccount = '/delete_account_view';

  //technicians (partner adds his own technicians; admin must approve them)
  static const myTechnicians = '/my_technicians_view';
  static const addTechnician = '/add_technician_view';

  //one technician's work history: counters, jobs list and one job's details
  static const technicianDetails = '/technician_details_view';
  static const technicianJobDetails = '/technician_job_details_view';
}
