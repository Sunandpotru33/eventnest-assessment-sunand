# Review Issues


1) User Role Selection Not Restricted
location: app/controllers/api/v1/auth_controller.rb:35 (register_params method)
category: Security
severity: Critical
short description: User can choose their own role during registration. It should default to 'customer' to prevent privilege escalation.

2) Potential SQL Injection in Event Search
location: app/controllers/api/v1/events_controller.rb:10 (search logic)
category: Security
severity: Critical
short description: Search parameter is interpolated directly into the SQL query, which can lead to SQL injection. Use parameterized queries or a search library.

3) Role Check for Event Actions
location: app/controllers/api/v1/events_controller.rb[78:103] (create, update, destroy actions)
category: Security
severity: High
short description: Only organizers and admins should be allowed to create, update, or destroy events. Role checks are mentioned but must be enforced.

4) Orders Not Scoped to User
location: app/controllers/api/v1/orders_controller.rb (index action)
category: Security
severity: High
short description: Orders are not scoped to the authenticated user, so any authenticated user can view all orders. Should be scoped to current user or admin-only.

5) Role Check for Ticket Tier Actions
location: app/controllers/api/v1/ticket_tiers_controller.rb[23:48] (create, update, destroy actions)
category: Security
severity: High
short description: Only organizers and admins should be allowed to create, update, or destroy ticket tiers. Role checks are mentioned but must be enforced.

6) Inefficient Ticket Inventory Updates
location: app/models/order.rb:41 (reserve_ticket_inventory method)
category: Performance
severity: Medium
short description: Method triggers multiple updates to ticket tiers, which can cause performance issues for large orders. Consider batch updates or more efficient inventory management.

7) Synchronous Email Sending
location: app/models/order.rb:54 (send_confirmation_email method)
category: Performance
severity: Low
short description: Confirmation emails are sent synchronously, which can slow down order processing. Use background jobs for email delivery in production.
