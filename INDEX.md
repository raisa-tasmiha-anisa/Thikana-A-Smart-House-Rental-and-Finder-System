# THIKANA – Project File & Component Index

> **Project**: THIKANA – Find Your Perfect Place to Call Home  
> **Course**: SE 206 – Software Engineering Lab / Project (UFTB)  
> **Web Entry Point**: [`src/main/webapp/index.jsp`](src/main/webapp/index.jsp) (`http://localhost:8080/Thikana/` or `http://localhost:8081/Thikana/`)

---

## 1. Root & Documentation Files

| File | Location | Purpose |
| :--- | :--- | :--- |
| `INDEX.md` | `INDEX.md`, `../INDEX.md` | Complete file, route, class, and database index of the project |
| `README.md` | `README.md`, `../README.md` | Setup, installation, architecture, default accounts, and evaluation guide |
| `PROJECT_WORK_REPORT.md` | `PROJECT_WORK_REPORT.md`, `../PROJECT_WORK_REPORT.md` | Comprehensive development log, technical stack compliance, and fixes report |
| `pom.xml` | `pom.xml` | Maven build configuration (JDK 21, Jakarta Servlet 6.0, JSTL 3.0, Jetty 12, WAR packaging) |
| `.gitignore` | `.gitignore` | Git ignore rules for Maven/IDE artifacts |
| `thikana_db.sql` | `database/thikana_db.sql`, `../database/thikana_db.sql` | Complete MySQL/MariaDB schema (12 tables) and BCrypt-hashed seed data |
| `Thikana.war` | `target/Thikana.war` | Deployable Jakarta EE 10 Web Application Archive for Apache Tomcat 10.1 |

---

## 2. Backend Java Packages (`src/main/java/com/thikana/`)

### 2.1 Entry & Configuration
| Class | Path | Responsibility |
| :--- | :--- | :--- |
| `Main` | `com/thikana/Main.java` | Utility entry class to print BCrypt hashes for default seed passwords |
| `DBConnection` | `com/thikana/config/DBConnection.java` | JDBC connection utility for `localhost:3306/thikana_db` |

### 2.2 Filters (`com/thikana/filter/`)
| Filter | Path | URL Pattern | Responsibility |
| :--- | :--- | :--- | :--- |
| `AuthFilter` | `com/thikana/filter/AuthFilter.java` | `/tenant/*`, `/landlord/*`, `/admin/*`, `/subscription/*`, `/payment/*` | Role-based route protection and session checks |
| `CsrfFilter` | `com/thikana/filter/CsrfFilter.java` | `/*` | Generates session `csrfToken` and validates tokens on non-multipart `POST` requests |

### 2.3 Controllers / Servlets (`com/thikana/controller/`)
| Servlet | Path | URL Mapping | Responsibility |
| :--- | :--- | :--- | :--- |
| `HomeServlet` | `com/thikana/controller/HomeServlet.java` | `/home`, `""` | Loads featured listings and renders `index.jsp` |
| `BrowsePropertiesServlet` | `com/thikana/controller/BrowsePropertiesServlet.java` | `/properties` | Multi-filter property search, sorting, and pagination |
| `PropertyDetailsServlet` | `com/thikana/controller/PropertyDetailsServlet.java` | `/property-details` | Displays property gallery, specs, landlord info, and favorite state |
| `LoginServlet` | `com/thikana/controller/LoginServlet.java` | `/login` | User authentication, remember-me, and role-based dashboard redirect |
| `RegisterServlet` | `com/thikana/controller/RegisterServlet.java` | `/register` | Public user registration (strictly `TENANT` or `LANDLORD`) |
| `LogoutServlet` | `com/thikana/controller/LogoutServlet.java` | `/logout` | Session invalidation and logout redirect |
| `ForgotPasswordServlet` | `com/thikana/controller/ForgotPasswordServlet.java` | `/forgot-password` | Generates time-limited 6-digit OTP and sends email / dev notice |
| `VerifyOtpServlet` | `com/thikana/controller/VerifyOtpServlet.java` | `/verify-otp` | Validates BCrypt-hashed OTP, expiry, and attempt limits |
| `ResetPasswordServlet` | `com/thikana/controller/ResetPasswordServlet.java` | `/reset-password` | Updates user password with BCrypt after OTP verification |
| `TenantDashboardServlet` | `com/thikana/controller/TenantDashboardServlet.java` | `/tenant/dashboard` | Tenant overview, requests, favorites, temporary pass, and profile updates |
| `LandlordDashboardServlet` | `com/thikana/controller/LandlordDashboardServlet.java` | `/landlord/dashboard` | Landlord KPIs, listing status toggle, inquiries, billing, and profile |
| `AddPropertyServlet` | `com/thikana/controller/AddPropertyServlet.java` | `/landlord/add-property` | Creates property listings with multi-image upload and quota checks |
| `EditPropertyServlet` | `com/thikana/controller/EditPropertyServlet.java` | `/landlord/edit-property` | Edits existing landlord property details |
| `DeletePropertyServlet` | `com/thikana/controller/DeletePropertyServlet.java` | `/landlord/delete-property` | Deletes landlord-owned property advertisements |
| `FavoriteServlet` | `com/thikana/controller/FavoriteServlet.java` | `/favorite` | Adds or removes tenant favorite properties |
| `RentalRequestServlet` | `com/thikana/controller/RentalRequestServlet.java` | `/rental-request` | Submits, cancels, approves, or rejects rental viewing requests |
| `ReportServlet` | `com/thikana/controller/ReportServlet.java` | `/report-property` | Submits property abuse/misleading listing reports |
| `SubscriptionServlet` | `com/thikana/controller/SubscriptionServlet.java` | `/subscription` | Displays Landlord & Tenant subscription plans and active status |
| `PaymentServlet` | `com/thikana/controller/PaymentServlet.java` | `/payment/submit` | Processes manual bKash, Nagad, and Bank Transfer submissions with receipt upload |
| `AdminDashboardServlet` | `com/thikana/controller/AdminDashboardServlet.java` | `/admin/dashboard` | Admin approvals, payment verification, user management, plan editor, reports, and logs |

### 2.4 Data Access Objects (`com/thikana/dao/`)
| DAO | Path | Primary Tables Managed |
| :--- | :--- | :--- |
| `UserDAO` | `com/thikana/dao/UserDAO.java` | `users` |
| `PropertyDAO` | `com/thikana/dao/PropertyDAO.java` | `properties`, `property_images` |
| `FavoriteDAO` | `com/thikana/dao/FavoriteDAO.java` | `favorites` |
| `RentalRequestDAO` | `com/thikana/dao/RentalRequestDAO.java` | `rental_requests` |
| `SubscriptionDAO` | `com/thikana/dao/SubscriptionDAO.java` | `subscription_plans`, `subscriptions` |
| `PaymentDAO` | `com/thikana/dao/PaymentDAO.java` | `payments`, `subscriptions`, `notifications`, `admin_activity_logs` |
| `NotificationDAO` | `com/thikana/dao/NotificationDAO.java` | `notifications` |
| `ReportDAO` | `com/thikana/dao/ReportDAO.java` | `reports` |
| `AdminActivityLogDAO` | `com/thikana/dao/AdminActivityLogDAO.java` | `admin_activity_logs` |

### 2.5 Domain Models (`com/thikana/model/`)
| Model | Path | Represents |
| :--- | :--- | :--- |
| `User` | `com/thikana/model/User.java` | Registered user (`TENANT`, `LANDLORD`, `ADMIN`) |
| `Property` | `com/thikana/model/Property.java` | Rental property listing and specifications |
| `PropertyImage` | `com/thikana/model/PropertyImage.java` | Property gallery image metadata |
| `RentalRequest` | `com/thikana/model/RentalRequest.java` | Tenant viewing/rental inquiry |
| `SubscriptionPlan` | `com/thikana/model/SubscriptionPlan.java` | Configurable tenant/landlord subscription tier |
| `Subscription` | `com/thikana/model/Subscription.java` | User subscription record with start/end dates |
| `Payment` | `com/thikana/model/Payment.java` | Manual payment verification record (bKash/Nagad/Bank) |
| `Notification` | `com/thikana/model/Notification.java` | User alert message |
| `Report` | `com/thikana/model/Report.java` | Property moderation report |
| `AdminActivityLog` | `com/thikana/model/AdminActivityLog.java` | Administrative audit log entry |

### 2.6 Utilities (`com/thikana/util/`)
| Utility | Path | Responsibility |
| :--- | :--- | :--- |
| `PasswordUtil` | `com/thikana/util/PasswordUtil.java` | BCrypt hashing (`gensalt(12)`), password verification, and 6-digit OTP generator |
| `FileUploadUtil` | `com/thikana/util/FileUploadUtil.java` | Image extension/size/MIME validation and UUID-based upload persistence |
| `EmailUtil` | `com/thikana/util/EmailUtil.java` | Jakarta Mail SMTP sender for password reset OTPs |

---

## 3. Frontend Webapp Files (`src/main/webapp/`)

### 3.1 Public Pages & Authentication
| File | Path | Purpose |
| :--- | :--- | :--- |
| `index.jsp` | `webapp/index.jsp` | Main landing page (hero search, featured properties, how it works, plans, contact) |
| `properties.jsp` | `webapp/properties.jsp` | Property search & filter catalog with sorting and pagination |
| `property-details.jsp` | `webapp/property-details.jsp` | Property gallery, specs, amenities, viewing inquiry modal, and report modal |
| `subscription.jsp` | `webapp/subscription.jsp` | Landlord & Tenant subscription plans and manual payment modal |
| `login.jsp` | `webapp/login.jsp` | User sign-in page |
| `register.jsp` | `webapp/register.jsp` | Tenant / Landlord account registration page |
| `forgot-password.jsp` | `webapp/forgot-password.jsp` | Password recovery Step 1 (request OTP) |
| `verify-otp.jsp` | `webapp/verify-otp.jsp` | Password recovery Step 2 (verify 6-digit OTP) |
| `reset-password.jsp` | `webapp/reset-password.jsp` | Password recovery Step 3 (set new password) |

### 3.2 Role Dashboards
| File | Path | Access Role | Purpose |
| :--- | :--- | :--- | :--- |
| `tenant/dashboard.jsp` | `webapp/tenant/dashboard.jsp` | `TENANT` | Overview, rental requests, saved properties, pass status, profile |
| `landlord/dashboard.jsp` | `webapp/landlord/dashboard.jsp` | `LANDLORD` | KPIs, property listings, tenant inquiries, billing history, profile |
| `landlord/add-property.jsp` | `webapp/landlord/add-property.jsp` | `LANDLORD` | New property advertisement submission with multi-image upload |
| `landlord/edit-property.jsp` | `webapp/landlord/edit-property.jsp` | `LANDLORD` | Edit existing property listing |
| `admin/dashboard.jsp` | `webapp/admin/dashboard.jsp` | `ADMIN` | Approvals, payment verification, user/plan management, reports, audit logs |

### 3.3 Assets, Uploads & Deployment Descriptor
| File / Folder | Path | Purpose |
| :--- | :--- | :--- |
| `style.css` | `webapp/assets/css/style.css` | Custom CSS3 design system (Navy `#142B4A`, Emerald `#159B79`, Off-White `#F7F9FC`) |
| `main.js` | `webapp/assets/js/main.js` | Vanilla JS for navigation drawer, dashboard tabs, modals, gallery switcher, alerts |
| `uploads/properties/` | `webapp/uploads/properties/` | Uploaded property listing images |
| `uploads/payments/` | `webapp/uploads/payments/` | Uploaded bKash/Nagad/Bank payment receipt screenshots |
| `web.xml` | `webapp/WEB-INF/web.xml` | Jakarta EE 10 (`version="6.0"`) deployment descriptor, welcome file `index.jsp`, session config |

---

## 4. Test Files (`src/test/java/com/thikana/`)

| Test Class | Path | Coverage |
| :--- | :--- | :--- |
| `PasswordUtilTest` | `com/thikana/util/PasswordUtilTest.java` | BCrypt hashing, verification, 6-digit OTP generation, null safety |
| `DAOTest` | `com/thikana/dao/DAOTest.java` | Live MySQL integration tests for logins, property search, subscriptions, favorites, requests, revenue |

---

## 5. Database Tables (`thikana_db`)

1. `users`
2. `properties`
3. `property_images`
4. `favorites`
5. `rental_requests`
6. `subscription_plans`
7. `subscriptions`
8. `payments`
9. `reports`
10. `notifications`
11. `admin_activity_logs`
12. `password_reset_otps`
