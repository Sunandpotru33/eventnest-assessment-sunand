# Review Issues


1) User Role Selection Not Restricted
location: app/controllers/api/v1/auth_controller.rb:35 (register_params method)
category: Security
severity: Critical
short description: User can choose their own role during registration. It should default to 'customer' to prevent privilege escalation.

    ### Proof

    ```bash
    curl --location 'http://localhost:3000/api/v1/auth/register' \
    --header 'Content-Type: application/json' \
    --data-raw '{
        "email": "sunand@example.com",
        "role": "admin",
        "name": "Sunand",
        "password": "password123"
    }'
    ```

    #### Output
    Before:

    ```json
    {
        "token": "eyJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjo2LCJleHAiOjE3NzU5MDc0NzF9.EnucGctSFHcxHo-sFiZkVrwFPe1JYvREPUEtYATG_HU",
        "user": {
            "id": 6,
            "name": "Sunand",
            "email": "sunand@example.com",
            "role": "admin"
        }
    }
    ```

    After:

    ```json
      {
      "token": "eyJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjo3LCJleHAiOjE3NzU5MDc2MzJ9.QoUspxjnQQfk5jbEdnk0pdrLsXISbWHQtFE5zCl4RNo",
      "user": {
          "id": 7,
          "name": "Sunand",
          "email": "sunandanother@example.com",
          "role": "attendee"
      }
    }
    ```

2) Potential SQL Injection in Event Search
location: app/controllers/api/v1/events_controller.rb:10 (search logic)
category: Security
severity: Critical
short description: Search parameter is interpolated directly into the SQL query, which can lead to SQL injection. Use parameterized queries or a search library.

    ### Proof
    ```bash
    curl --location 'http://localhost:3000/api/v1/events?search=%27)%20OR%201%3D1%20--' \
    --header 'Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjozLCJleHAiOjE3NzU5MDY2ODJ9.JlxDe-aSx2BnuKNNucBS_xS_i9E4dWADS2D_fKNfL48'
    ```

    #### Logs

    ```bash
    Started GET "/api/v1/events?search=%27)%20OR%201=1%20--" for ::1 at 2026-04-10 16:56:13 +0530
    Processing by Api::V1::EventsController#index as */*
      Parameters: {"search"=>"') OR 1=1 --"}
      Event Load (0.5ms)  SELECT "events".* FROM "events" WHERE "events"."status" = $1 AND (starts_at > '2026-04-10 11:26:13.177341') AND (title LIKE '%') OR 1=1 --%' OR description LIKE '%') OR 1=1 --%') ORDER BY starts_at ASC  [["status", "published"]]
      ↳ app/controllers/api/v1/events_controller.rb:23:in `map'
      User Load (0.2ms)  SELECT "users".* FROM "users" WHERE "users"."id" = $1 LIMIT $2  [["id", 1], ["LIMIT", 1]]
      ↳ app/controllers/api/v1/events_controller.rb:33:in `block in index'
      TicketTier Sum (0.3ms)  SELECT SUM("ticket_tiers"."quantity") FROM "ticket_tiers" WHERE "ticket_tiers"."event_id" = $1  [["event_id", 1]]
      ↳ app/models/event.rb:17:in `total_tickets'
      TicketTier Sum (0.2ms)  SELECT SUM("ticket_tiers"."sold_count") FROM "ticket_tiers" WHERE "ticket_tiers"."event_id" = $1  [["event_id", 1]]
      ↳ app/models/event.rb:21:in `total_sold'
      TicketTier Load (0.1ms)  SELECT "ticket_tiers".* FROM "ticket_tiers" WHERE "ticket_tiers"."event_id" = $1  [["event_id", 1]]
    ```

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

    ### Proof
    ```bash
    => #<User:0x00007b5b707cec68
    id: 3,
    email: "ananya@example.com",
    password_digest: "[FILTERED]",
    name: "Ananya Gupta",
    role: "attendee",
    phone: nil,
    created_at: Fri, 10 Apr 2026 10:11:18.671167000 UTC +00:00,
    updated_at: Fri, 10 Apr 2026 10:11:18.671167000 UTC +00:00>
    [3] pry(main)> Order.second
      Order Load (0.5ms)  SELECT "orders".* FROM "orders" ORDER BY "orders"."id" ASC LIMIT $1 OFFSET $2  [["LIMIT", 1], ["OFFSET", 1]]
    => #<Order:0x00007b5b704b9d98
    id: 2,
    user_id: 4,
    event_id: 2,
    status: "confirmed",
    total_amount: 0.4999e4,
    confirmation_number: "EVN-E5F6G7H8",
    created_at: Fri, 10 Apr 2026 10:11:19.407558000 UTC +00:00,
    updated_at: Fri, 10 Apr 2026 10:11:19.407558000 UTC +00:00>
    [4] pry(main)> Order.second.user
      Order Load (0.6ms)  SELECT "orders".* FROM "orders" ORDER BY "orders"."id" ASC LIMIT $1 OFFSET $2  [["LIMIT", 1], ["OFFSET", 1]]
      User Load (0.4ms)  SELECT "users".* FROM "users" WHERE "users"."id" = $1 LIMIT $2  [["id", 4], ["LIMIT", 1]]
    => #<User:0x00007b5b704beed8
    id: 4,
    email: "vikram@example.com",
    password_digest: "[FILTERED]",
    name: "Vikram Patel",
    role: "attendee",
    phone: nil,
    created_at: Fri, 10 Apr 2026 10:11:18.914245000 UTC +00:00,
    updated_at: Fri, 10 Apr 2026 10:11:18.914245000 UTC +00:00>
    [5] pry(main)>
    ```

    ```bash
      curl --location 'http://localhost:3000/api/v1/orders/2' \
      --header 'Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJ1c2VyX2lkIjozLCJleHAiOjE3NzU5MDY2ODJ9.JlxDe-aSx2BnuKNNucBS_xS_i9E4dWADS2D_fKNfL48'
    ```
    ```json
      {
        "id": 2,
        "confirmation_number": "EVN-E5F6G7H8",
        "status": "confirmed",
        "total_amount": 4999.0,
        "event": {
            "id": 2,
            "title": "RailsConf India 2025",
            "starts_at": "2026-05-15T10:11:19.108Z"
        },
        "items": [
            {
                "ticket_tier": "Premium (with Workshop)",
                "quantity": 1,
                "unit_price": 4999.0,
                "subtotal": 4999.0
            }
        ],
        "payment": {
            "status": "completed",
            "provider_reference": "ch_xyz789ghi012"
        }
      }
    ```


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
