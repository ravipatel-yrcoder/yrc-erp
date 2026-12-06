CREATE TABLE `activities` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `entity_type` enum('lead','customer','sales_order') NOT NULL,
  `entity_id` bigint unsigned NOT NULL,
  `activity_type` enum('call','email','meeting','todo') NOT NULL,
  `summary` varchar(255) NOT NULL,
  `due_date` date NOT NULL,
  `due_time` time DEFAULT NULL,
  `assigned_to` bigint unsigned DEFAULT NULL,
  `description` text,
  `status` enum('pending','in_progress','completed','cancelled','skipped') NOT NULL DEFAULT 'pending',
  `priority` enum('low','medium','high','urgent') NOT NULL DEFAULT 'medium',
  `completed_at` datetime DEFAULT NULL,
  `outcome` text,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `started_at` datetime DEFAULT NULL,
  `completed_by` bigint unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_company_due` (`company_id`,`due_date`),
  KEY `fk_activities_completed_by` (`completed_by`),
  KEY `idx_entity` (`entity_type`,`entity_id`),
  KEY `idx_assigned_due` (`company_id`,`assigned_to`,`status`,`due_date`),
  CONSTRAINT `fk_activities_completed_by` FOREIGN KEY (`completed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `attachments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `entity` enum('activity','crm_lead_history','sales_order_history','purchase_order_history') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `entity_id` bigint unsigned NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `original_name` varchar(255) NOT NULL,
  `file_size` int unsigned NOT NULL DEFAULT '0',
  `mime_type` varchar(100) NOT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_entity` (`entity`,`entity_id`),
  KEY `idx_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `auth_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `token_type` enum('access','refresh') NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `revoked` tinyint(1) DEFAULT '0',
  `device_info` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `last_used_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `token_hash_token_type` (`token_hash`,`token_type`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_token_hash` (`token_hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `companies` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) NOT NULL,
  `legal_name` varchar(255) DEFAULT NULL,
  `email` varchar(191) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `zipcode` varchar(20) DEFAULT NULL,
  `gstin` varchar(15) DEFAULT NULL,
  `pan` varchar(10) DEFAULT NULL,
  `tan` varchar(10) DEFAULT NULL,
  `cin` varchar(21) DEFAULT NULL,
  `logo_path` varchar(500) DEFAULT NULL,
  `signature_path` varchar(500) DEFAULT NULL,
  `contact_name` varchar(150) DEFAULT NULL,
  `contact_email` varchar(191) DEFAULT NULL,
  `contact_phone` varchar(50) DEFAULT NULL,
  `status` enum('active','inactive','suspended') DEFAULT 'active',
  `timezone` varchar(50) DEFAULT 'UTC',
  `currency` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'INR',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `company_locations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(255) NOT NULL,
  `code` varchar(50) DEFAULT NULL,
  `type` enum('head_office','branch','warehouse','store','factory','workshop','customer_site','vendor_site','virtual') NOT NULL DEFAULT 'head_office',
  `address_line1` varchar(255) DEFAULT NULL,
  `address_line2` varchar(255) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `zip` varchar(10) DEFAULT NULL,
  `is_main` enum('0','1') NOT NULL DEFAULT '1',
  `status` enum('active','inactive','archived') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active',
  `created_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `company_roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `slug` varchar(100) NOT NULL,
  `description` text,
  `is_admin` tinyint(1) NOT NULL DEFAULT '0',
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_role_slug` (`company_id`,`slug`),
  KEY `idx_company` (`company_id`),
  CONSTRAINT `fk_cr_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `company_settings` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL,
  `setting_key` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `setting_value` text COLLATE utf8mb4_unicode_ci,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_setting` (`company_id`,`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE `company_subscription_modules` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `subscription_id` bigint unsigned NOT NULL,
  `module_id` bigint unsigned NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `activated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sub_module` (`subscription_id`,`module_id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_module` (`module_id`),
  CONSTRAINT `fk_csm_module` FOREIGN KEY (`module_id`) REFERENCES `modules` (`id`),
  CONSTRAINT `fk_csm_subscription` FOREIGN KEY (`subscription_id`) REFERENCES `company_subscriptions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `company_subscriptions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `plan_id` bigint unsigned NOT NULL,
  `is_current` tinyint(1) NOT NULL DEFAULT '1',
  `status` enum('trial','pilot','active','past_due','cancelled','suspended') NOT NULL DEFAULT 'trial',
  `billing_cycle` enum('monthly','annual') NOT NULL DEFAULT 'monthly',
  `agreed_base_price` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `agreed_extra_user_price` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `free_users_included` tinyint unsigned NOT NULL DEFAULT '3',
  `purchased_extra_seats` tinyint unsigned NOT NULL DEFAULT '0',
  `razorpay_customer_id` varchar(100) DEFAULT NULL,
  `razorpay_subscription_id` varchar(100) DEFAULT NULL,
  `trial_ends_at` datetime DEFAULT NULL,
  `pilot_until` datetime DEFAULT NULL,
  `current_period_start` datetime DEFAULT NULL,
  `current_period_end` datetime DEFAULT NULL,
  `notes` text,
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company_current` (`company_id`,`is_current`),
  KEY `idx_status` (`status`),
  KEY `idx_plan` (`plan_id`),
  CONSTRAINT `fk_cs_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_cs_plan` FOREIGN KEY (`plan_id`) REFERENCES `subscription_plans` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `crm_lead_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `lead_id` bigint unsigned NOT NULL,
  `log_type` enum('created','note','stage_change','status_updated','activity_done','system','updated_notes','updated_details','assigned_changed','converted_to_customer','linked_to_customer','quotation_created','quotation_confirmed','quotation_cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `title` varchar(255) NOT NULL,
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_lead` (`lead_id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_event` (`log_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `crm_leads` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `lead_code` varchar(50) NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `stage_id` bigint unsigned DEFAULT NULL,
  `sort_order` int unsigned NOT NULL DEFAULT '0',
  `status` enum('active','won','lost') NOT NULL DEFAULT 'active',
  `probability` tinyint unsigned NOT NULL DEFAULT '10',
  `salutation` varchar(20) DEFAULT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `company_name` varchar(255) DEFAULT NULL,
  `display_name` varchar(255) NOT NULL,
  `job_title` varchar(100) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `address_line1` varchar(255) DEFAULT NULL,
  `address_line2` varchar(255) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `country` varchar(10) DEFAULT 'IN',
  `expected_revenue` decimal(15,4) DEFAULT NULL,
  `won_revenue` decimal(15,4) DEFAULT NULL,
  `expected_close_date` date DEFAULT NULL,
  `source` varchar(100) DEFAULT NULL,
  `external_id` varchar(100) DEFAULT NULL,
  `lead_type` varchar(50) DEFAULT NULL,
  `product_interest` json DEFAULT NULL,
  `priority` enum('low','medium','high') NOT NULL DEFAULT 'medium',
  `tags` json DEFAULT NULL,
  `assigned_to` bigint unsigned DEFAULT NULL,
  `customer_id` bigint unsigned DEFAULT NULL,
  `converted_at` datetime DEFAULT NULL,
  `lost_reason` varchar(255) DEFAULT NULL,
  `closed_at` datetime DEFAULT NULL,
  `notes` text,
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_lead_code` (`company_id`,`lead_code`),
  KEY `idx_stage` (`company_id`,`stage_id`),
  KEY `idx_status` (`company_id`,`status`),
  KEY `idx_assigned` (`company_id`,`assigned_to`),
  KEY `idx_customer` (`customer_id`),
  KEY `idx_email` (`email`),
  KEY `idx_phone` (`phone`),
  KEY `idx_company_stage_sort` (`company_id`,`stage_id`,`sort_order`),
  KEY `idx_external_id` (`company_id`,`source`,`external_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `crm_stages` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `probability` tinyint unsigned NOT NULL DEFAULT '0',
  `sort_order` smallint unsigned NOT NULL DEFAULT '0',
  `is_won` tinyint(1) NOT NULL DEFAULT '0',
  `is_lost` tinyint(1) NOT NULL DEFAULT '0',
  `color` varchar(20) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_company_sort` (`company_id`,`sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `customer_addresses` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `customer_id` bigint unsigned NOT NULL,
  `address_type` enum('billing','shipping','other') NOT NULL DEFAULT 'billing',
  `label` varchar(100) DEFAULT NULL,
  `attention` varchar(255) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `address_line1` varchar(255) DEFAULT NULL,
  `address_line2` varchar(255) DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `country` varchar(10) NOT NULL DEFAULT 'IN',
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ca_company_customer` (`company_id`,`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `customer_contacts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `customer_id` bigint unsigned NOT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `title` varchar(50) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cc_company_customer` (`company_id`,`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `customer_groups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cg_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `customers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `customer_code` varchar(50) DEFAULT NULL,
  `customer_group_id` bigint unsigned DEFAULT NULL,
  `customer_type` enum('company','individual') NOT NULL DEFAULT 'company',
  `salutation` varchar(20) DEFAULT NULL,
  `first_name` varchar(100) DEFAULT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `company_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `display_name` varchar(255) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `pan` varchar(20) DEFAULT NULL,
  `gstin` varchar(20) DEFAULT NULL,
  `currency_code` varchar(10) NOT NULL DEFAULT 'INR',
  `payment_term_id` bigint unsigned DEFAULT NULL,
  `credit_limit` decimal(15,4) DEFAULT NULL,
  `price_list_id` bigint unsigned DEFAULT NULL,
  `notes` text,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_customers_company` (`company_id`),
  KEY `idx_customers_group` (`customer_group_id`),
  KEY `idx_customers_price_list` (`price_list_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `features` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `module_id` int DEFAULT NULL,
  `key` varchar(100) NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text,
  `route` varchar(191) DEFAULT NULL,
  `route_type` enum('front','api','both') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'front',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `access_level` enum('public','admin','super_admin') NOT NULL DEFAULT 'public',
  `is_scopeable` tinyint(1) NOT NULL DEFAULT '0',
  `sort_order` tinyint unsigned NOT NULL DEFAULT '0',
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_module` (`module_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_adjustments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `location_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `quantity` decimal(15,2) NOT NULL,
  `adjustment_type` enum('initial','increase','decrease') NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `notes` text,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_product` (`product_id`),
  KEY `idx_location` (`location_id`),
  KEY `idx_type` (`adjustment_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_lot_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `lot_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `log_type` enum('created','reserved','reservation_released','consumed','produced','dispatched','received','returned_to_stock','location_moved','adjustment_in','adjustment_out','scrapped','status_changed') NOT NULL,
  `title` varchar(255) NOT NULL,
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_lot` (`lot_id`),
  KEY `idx_product` (`product_id`),
  KEY `idx_log_type` (`log_type`),
  KEY `idx_reference` (`reference_type`,`reference_id`),
  KEY `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_lot_stock` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `location_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `lot_id` bigint unsigned NOT NULL,
  `quantity` decimal(15,2) NOT NULL DEFAULT '0.00',
  `reserved_qty` decimal(15,2) NOT NULL DEFAULT '0.00',
  `picked_qty` decimal(15,2) NOT NULL DEFAULT '0.00',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `company_id` (`company_id`,`location_id`,`product_id`,`lot_id`),
  KEY `idx_company_id` (`company_id`),
  KEY `idx_location_id` (`location_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_lot_id` (`lot_id`),
  KEY `idx_location_product` (`location_id`,`product_id`),
  KEY `idx_lot_location` (`lot_id`,`location_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_lots` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `lot_number` varchar(150) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `manufacture_date` date DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `status` enum('active','inactive','archived','quarantine','on_hold','rejected','expired','consumed','scrapped') NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `company_id` (`company_id`,`product_id`,`lot_number`),
  KEY `idx_company_id` (`company_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_mfg_date` (`manufacture_date`),
  KEY `idx_expiry` (`expiry_date`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_product_stock` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `location_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `unrestricted_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `blocked_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `quality_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `reserved_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `created_at` datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `company_id_location_id_product_id` (`company_id`,`location_id`,`product_id`),
  KEY `fk_inventory_stock_location` (`location_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `fk_inventory_stock_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_inventory_stock_location` FOREIGN KEY (`location_id`) REFERENCES `company_locations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `inv_product_stock_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_sequence_patterns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned DEFAULT NULL COMMENT 'NULL for Global Pattern',
  `name` varchar(255) DEFAULT NULL,
  `pattern` varchar(100) NOT NULL,
  `last_number` bigint NOT NULL DEFAULT '0',
  `reset_period` enum('none','monthly','yearly') NOT NULL DEFAULT 'none',
  `sequence_type` enum('lot','serial','both') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'both',
  `padding` int NOT NULL DEFAULT '6',
  `created_at` datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_inv_seq_company_product_type` (`company_id`,`product_id`,`sequence_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_serial_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `serial_id` bigint unsigned NOT NULL,
  `log_type` enum('created','reserved','reservation_released','mo_issued','mo_consumed','mo_returned','mo_scrapped','produced','dispatched','dn_cancelled','dn_returned','received','return_to_supplier','cust_returned','cust_returned_blocked','cust_returned_quality','to_blocked','from_blocked','to_quality','from_quality','blocked_to_quality','quality_to_blocked','location_moved','adjustment_in','adjustment_out','consumed','returned_to_stock','scrapped','status_changed','lost','repair') NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `meta` json DEFAULT NULL,
  `reference_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_serial` (`serial_id`),
  KEY `idx_product` (`product_id`),
  KEY `idx_log_type` (`log_type`),
  KEY `idx_reference` (`reference_type`,`reference_id`),
  KEY `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_serial_stock` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `location_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `serial_id` bigint unsigned NOT NULL,
  `state_doc_type` varchar(50) DEFAULT NULL,
  `state_doc_id` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `company_id` (`company_id`,`serial_id`),
  KEY `idx_company_id` (`company_id`),
  KEY `idx_location_id` (`location_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_serial_id` (`serial_id`),
  KEY `idx_location_product` (`location_id`,`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_serials` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `serial_number` varchar(150) NOT NULL,
  `lot_id` bigint unsigned DEFAULT NULL,
  `status` enum('in_stock','reserved','picked','in_transit','sold','returned','quality','blocked','repair','lost','scrapped','consumed') NOT NULL DEFAULT 'in_stock',
  `qc_status` enum('pending','pass','fail') DEFAULT NULL,
  `warranty_start` date DEFAULT NULL,
  `warranty_end` date DEFAULT NULL,
  `activated_at` datetime DEFAULT NULL,
  `notes` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `company_id` (`company_id`,`serial_number`),
  KEY `idx_company_id` (`company_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_lot_id` (`lot_id`),
  KEY `idx_status` (`status`),
  KEY `idx_warranty` (`warranty_end`),
  KEY `idx_serial_number` (`company_id`,`serial_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `inv_stock_allocations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL,
  `product_id` int unsigned NOT NULL,
  `location_id` int unsigned NOT NULL,
  `document_type` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `document_id` int unsigned NOT NULL,
  `document_number` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `document_line_id` int unsigned NOT NULL DEFAULT '0',
  `allocation_type` enum('reservation','quality','blocked') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'reservation',
  `quantity` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_alloc` (`company_id`,`product_id`,`location_id`,`document_type`,`document_id`,`document_line_id`,`allocation_type`),
  KEY `idx_lookup` (`company_id`,`product_id`,`location_id`),
  KEY `idx_document` (`company_id`,`document_type`,`document_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE `inv_stock_movements` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `location_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `movement_type` enum('adjust_in','adjust_out','transfer_in','transfer_out','purchase_receipt','sale','dn_cancelled','dn_returned','cust_return','cust_return_blocked','cust_return_quality','return_to_supplier','mo_issue','mo_produce','mo_return','scrap','to_blocked','from_blocked','to_quality','from_quality','blocked_to_quality','quality_to_blocked') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `old_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `qty_change` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `new_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company_id` (`company_id`),
  KEY `idx_product_id` (`product_id`),
  KEY `idx_location_id` (`location_id`),
  KEY `idx_reference` (`reference_type`,`reference_id`),
  KEY `idx_created_by` (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `login_rate_limits` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ip` varchar(45) NOT NULL,
  `attempts` tinyint unsigned NOT NULL DEFAULT '0',
  `blocked_until` datetime DEFAULT NULL,
  `last_attempt_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ip` (`ip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_bom_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `bom_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `qty` decimal(15,4) NOT NULL DEFAULT '1.0000',
  `product_uom_id` bigint unsigned DEFAULT NULL,
  `uom_code` varchar(10) DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `sort_order` int unsigned NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_bom` (`bom_id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_product` (`product_id`),
  CONSTRAINT `fk_mbi_bom` FOREIGN KEY (`bom_id`) REFERENCES `manufacturing_boms` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_boms` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `output_qty` decimal(15,4) NOT NULL DEFAULT '1.0000',
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `notes` text,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_company_product` (`company_id`,`product_id`),
  KEY `idx_default` (`company_id`,`product_id`,`is_default`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned NOT NULL,
  `log_type` varchar(50) NOT NULL,
  `title` varchar(255) NOT NULL,
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_order` (`manufacturing_order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_material_allocation_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `allocation_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `material_item_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `allocated_qty` decimal(15,4) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_allocation` (`allocation_id`),
  KEY `idx_order` (`manufacturing_order_id`),
  KEY `idx_material_item` (`material_item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_material_allocation_serials` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `allocation_item_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `serial_id` bigint unsigned NOT NULL,
  `manufacturing_order_output_id` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_allocation_item` (`allocation_item_id`),
  KEY `idx_order` (`manufacturing_order_id`),
  KEY `idx_output` (`manufacturing_order_output_id`),
  KEY `idx_serial` (`serial_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_material_allocations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `status` enum('active','cancelled') NOT NULL DEFAULT 'active',
  `notes` varchar(255) DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `cancelled_by` bigint unsigned DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_order` (`manufacturing_order_id`),
  KEY `idx_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_material_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `planned_qty` decimal(15,4) NOT NULL,
  `actual_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `product_uom_id` bigint unsigned DEFAULT NULL,
  `uom_code` varchar(10) DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `sort_order` int unsigned NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_order` (`manufacturing_order_id`),
  KEY `idx_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_material_return_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `return_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `material_item_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `returned_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `type` enum('regular','scrap') NOT NULL DEFAULT 'regular',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_return` (`return_id`),
  KEY `idx_order` (`manufacturing_order_id`),
  KEY `idx_material_item` (`material_item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_material_return_serials` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `return_item_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `material_item_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `serial_id` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_return_item` (`return_item_id`),
  KEY `idx_order` (`manufacturing_order_id`),
  KEY `idx_serial` (`serial_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_material_returns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `notes` text,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_order` (`manufacturing_order_id`),
  KEY `idx_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_output_consumptions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `output_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `material_item_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `consumed_qty` decimal(15,4) NOT NULL,
  `serial_id` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_output` (`output_id`),
  KEY `idx_material_item` (`material_item_id`),
  KEY `idx_serial` (`serial_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_output_serials` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `output_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `serial_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_output` (`output_id`),
  KEY `idx_serial` (`serial_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_order_outputs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `manufacturing_order_id` bigint unsigned NOT NULL,
  `output_qty` decimal(15,4) NOT NULL,
  `destination_location_id` bigint unsigned NOT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_order` (`manufacturing_order_id`),
  KEY `idx_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `manufacturing_orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `mo_number` varchar(20) NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `bom_id` bigint unsigned NOT NULL,
  `bom_name` varchar(100) NOT NULL,
  `source_location_id` bigint unsigned DEFAULT NULL,
  `destination_location_id` bigint unsigned DEFAULT NULL,
  `planned_qty` decimal(15,4) NOT NULL,
  `produced_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `planned_date` date DEFAULT NULL,
  `status` enum('draft','confirmed','in_production','completed','cancelled') NOT NULL DEFAULT 'draft',
  `allocation_status` enum('not_allocated','partially_allocated','fully_allocated') NOT NULL DEFAULT 'not_allocated',
  `notes` text,
  `origin_type` enum('manual','sales_order','mrp_plan') NOT NULL DEFAULT 'manual',
  `origin_id` bigint unsigned DEFAULT NULL,
  `track_serial_genealogy` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` bigint unsigned NOT NULL,
  `confirmed_by` bigint unsigned DEFAULT NULL,
  `confirmed_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_mo_number` (`company_id`,`mo_number`),
  KEY `idx_company` (`company_id`),
  KEY `idx_company_product` (`company_id`,`product_id`),
  KEY `idx_status` (`company_id`,`status`),
  KEY `idx_location` (`source_location_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `module_feature_map` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `module_id` bigint unsigned NOT NULL,
  `feature_id` bigint unsigned NOT NULL,
  `display_name` varchar(100) DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_module_feature` (`module_id`,`feature_id`),
  KEY `idx_module` (`module_id`),
  KEY `idx_feature` (`feature_id`),
  CONSTRAINT `fk_mfi_feature` FOREIGN KEY (`feature_id`) REFERENCES `features` (`id`),
  CONSTRAINT `fk_mfi_module` FOREIGN KEY (`module_id`) REFERENCES `modules` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `modules` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `key` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text,
  `icon` varchar(100) DEFAULT NULL,
  `sort_order` tinyint unsigned NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `is_system` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_key` (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `password_resets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned NOT NULL,
  `token_hash` varchar(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_token_hash` (`token_hash`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `payment_terms` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `days` int unsigned NOT NULL DEFAULT '0',
  `description` varchar(255) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_company_name` (`company_id`,`name`),
  KEY `idx_company` (`company_id`),
  KEY `idx_days` (`days`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `permissions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `feature_id` bigint unsigned NOT NULL,
  `action` varchar(50) NOT NULL,
  `label` varchar(191) NOT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_perm` (`feature_id`,`action`),
  KEY `idx_feature` (`feature_id`),
  CONSTRAINT `fk_perm_feature` FOREIGN KEY (`feature_id`) REFERENCES `features` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `price_list_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `price_list_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `unit_price` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `min_qty` decimal(15,4) NOT NULL DEFAULT '1.0000',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pli_list_product` (`price_list_id`,`product_id`),
  KEY `idx_pli_company_list` (`company_id`,`price_list_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `price_lists` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `currency_code` varchar(10) NOT NULL DEFAULT 'INR',
  `description` text,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pl_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `product_categories` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `parent_id` bigint DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `code` varchar(50) DEFAULT NULL,
  `description` text,
  `status` enum('active','inactive','archived') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `parent_id` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `product_masters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text,
  `category_id` bigint DEFAULT NULL,
  `type` enum('goods','service','combo') NOT NULL DEFAULT 'goods',
  `structure_type` enum('simple','variable') NOT NULL DEFAULT 'simple',
  `image_url` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `status` enum('active','inactive','archived') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `product_masters_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `product_categories` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `product_taxes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `tax_id` bigint unsigned NOT NULL,
  `apply_on` enum('sale','purchase') NOT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_product_tax` (`company_id`,`product_id`,`tax_id`,`apply_on`),
  KEY `fk_product_tax_product` (`product_id`),
  KEY `fk_product_tax_tax` (`tax_id`),
  KEY `fk_product_tax_created_by` (`created_by`),
  KEY `idx_product_tax_company_product` (`company_id`,`product_id`),
  KEY `idx_product_tax_company_tax` (`company_id`,`tax_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `product_uoms` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `base_uom_id` bigint unsigned NOT NULL,
  `conversion_factor` decimal(18,4) NOT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `is_base` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `products` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `master_id` bigint unsigned NOT NULL,
  `name` varchar(255) NOT NULL,
  `sku` varchar(100) DEFAULT NULL,
  `description` text,
  `base_uom_id` bigint unsigned NOT NULL,
  `cost_price` decimal(15,4) DEFAULT NULL,
  `sale_price` decimal(15,4) DEFAULT NULL,
  `stock_tracking_method` enum('none','quantity','lot','serial') DEFAULT 'none',
  `barcode` varchar(100) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive','archived') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_order_grn_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `purchase_order_grn_id` bigint unsigned NOT NULL,
  `log_type` enum('created','received','cancelled','status_changed','updated_line_items') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `reference_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_grn` (`purchase_order_grn_id`),
  KEY `idx_event` (`log_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_order_grn_item_lots` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `purchase_order_grn_item_id` bigint unsigned NOT NULL,
  `lot_number` varchar(100) NOT NULL,
  `vendor_lot_number` varchar(100) DEFAULT NULL,
  `received_qty` decimal(15,2) NOT NULL,
  `expiry_date` date DEFAULT NULL,
  `manufactured_date` date DEFAULT NULL,
  `status` enum('available','quarantine') NOT NULL DEFAULT 'available',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_grn_item` (`purchase_order_grn_item_id`),
  KEY `idx_lot_number` (`lot_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_order_grn_item_serials` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `purchase_order_grn_id` bigint unsigned NOT NULL,
  `purchase_order_grn_item_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned NOT NULL,
  `serial_number` varchar(100) NOT NULL,
  `status` enum('available','quarantine','received') NOT NULL DEFAULT 'available',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_company_serial` (`company_id`,`serial_number`),
  KEY `idx_grn_item` (`purchase_order_grn_item_id`),
  KEY `idx_grn` (`purchase_order_grn_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_order_grn_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `purchase_order_grn_id` bigint unsigned NOT NULL,
  `purchase_order_item_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `ordered_qty` decimal(15,2) NOT NULL,
  `received_qty` decimal(15,2) NOT NULL,
  `rejected_qty` decimal(15,2) NOT NULL DEFAULT '0.00',
  `notes` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_grn` (`purchase_order_grn_id`),
  KEY `idx_po_item` (`purchase_order_item_id`),
  KEY `idx_product` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_order_grn_movements` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `purchase_order_grn_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `location_id` bigint unsigned NOT NULL,
  `qty` decimal(15,2) NOT NULL,
  `tracking_type` enum('quantity','lot','serial') NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_grn` (`purchase_order_grn_id`),
  KEY `idx_product` (`product_id`),
  KEY `idx_location` (`location_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_order_grns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `purchase_order_id` bigint unsigned NOT NULL,
  `grn_number` varchar(50) NOT NULL,
  `status` enum('draft','in_transit','received','cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'draft',
  `received_date` date DEFAULT NULL,
  `received_by` bigint unsigned DEFAULT NULL,
  `in_transit_date` date DEFAULT NULL,
  `location_id` bigint unsigned NOT NULL,
  `vendor_document_number` varchar(100) DEFAULT NULL,
  `vendor_document_date` date DEFAULT NULL,
  `notes` text,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_company_grn` (`company_id`,`grn_number`),
  KEY `idx_company` (`company_id`),
  KEY `idx_purchase_order` (`purchase_order_id`),
  KEY `idx_location` (`location_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_order_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `purchase_order_id` bigint unsigned NOT NULL,
  `log_type` enum('created','updated_details','updated_line_items','status_changed','received','cancelled','message','attachment_added','email_sent') NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `reference_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_po` (`purchase_order_id`),
  KEY `idx_event` (`log_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_order_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `purchase_order_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `ordered_qty` decimal(15,2) NOT NULL,
  `product_uom_id` bigint unsigned NOT NULL,
  `conversion_factor_snapshot` decimal(18,2) NOT NULL,
  `uom_code` varchar(10) NOT NULL,
  `received_qty` decimal(15,2) NOT NULL DEFAULT '0.00',
  `unit_price` decimal(15,4) NOT NULL,
  `discount_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_info` json DEFAULT NULL,
  `tax_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `tax_info` json DEFAULT NULL,
  `line_total` decimal(15,4) NOT NULL,
  `expense_account_id` bigint unsigned DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_po` (`purchase_order_id`),
  KEY `idx_product` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `purchase_orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `location_id` bigint unsigned NOT NULL,
  `vendor_id` bigint unsigned NOT NULL,
  `currency_code` varchar(10) NOT NULL DEFAULT 'INR',
  `po_number` varchar(50) NOT NULL,
  `receiving_type` enum('inventory','drop_ship') NOT NULL DEFAULT 'inventory',
  `receiving_location_id` bigint unsigned DEFAULT NULL,
  `delivery_address_text` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `delivery_address_snapshot` json DEFAULT NULL,
  `reference` varchar(100) DEFAULT NULL,
  `order_date` date NOT NULL,
  `confirmation_date` date DEFAULT NULL,
  `expected_delivery_date` date DEFAULT NULL,
  `payment_terms` varchar(50) DEFAULT NULL,
  `shipment_preference` varchar(100) DEFAULT NULL,
  `status` enum('draft','confirmed','partially_received','received','cancelled','closed') NOT NULL DEFAULT 'draft',
  `notes` text,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `company_id` (`company_id`,`po_number`),
  KEY `idx_company` (`company_id`),
  KEY `idx_vendor` (`vendor_id`),
  KEY `idx_location` (`location_id`),
  KEY `idx_receiving_location` (`receiving_location_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `role_module_activations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `role_id` int NOT NULL,
  `module_id` int NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_role_module` (`role_id`,`module_id`),
  KEY `idx_role_id` (`role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE `role_permissions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `role_id` bigint unsigned NOT NULL,
  `permission_id` bigint unsigned NOT NULL,
  `data_scope` enum('own','team','all') NOT NULL DEFAULT 'all',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_role_perm` (`role_id`,`permission_id`),
  KEY `idx_role` (`role_id`),
  KEY `fk_rp_permission` (`permission_id`),
  CONSTRAINT `fk_rp_permission` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`),
  CONSTRAINT `fk_rp_role` FOREIGN KEY (`role_id`) REFERENCES `company_roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sales_deliveries` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `dn_number` varchar(50) NOT NULL,
  `sales_order_id` bigint unsigned DEFAULT NULL,
  `customer_id` bigint unsigned NOT NULL,
  `location_id` bigint unsigned NOT NULL,
  `back_order_of` bigint unsigned DEFAULT NULL,
  `fulfilment_type` enum('pickup','ship','drop_ship','internal_transfer','third_party') NOT NULL,
  `status` enum('draft','dispatched','delivered','cancelled','returned','lost') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'draft',
  `dispatch_date` date DEFAULT NULL,
  `delivery_date` date DEFAULT NULL,
  `carrier` varchar(100) DEFAULT NULL,
  `tracking_number` varchar(100) DEFAULT NULL,
  `shipping_address_snapshot` text COMMENT 'JSON snapshot of shipping address',
  `notes` text,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_dn_number` (`company_id`,`dn_number`),
  KEY `idx_sd_company` (`company_id`),
  KEY `idx_sd_sales_order` (`sales_order_id`),
  KEY `idx_sd_customer` (`customer_id`),
  KEY `idx_sd_status` (`status`),
  KEY `idx_sd_back_order_of` (`back_order_of`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sales_delivery_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `sales_delivery_id` bigint unsigned NOT NULL,
  `log_type` enum('created','updated_details','updated_items','status_changed') NOT NULL,
  `title` varchar(255) NOT NULL,
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_sdh_delivery` (`sales_delivery_id`),
  KEY `idx_sdh_company` (`company_id`),
  KEY `idx_event` (`log_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sales_delivery_item_lots` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `sales_delivery_id` bigint unsigned NOT NULL,
  `sales_delivery_item_id` bigint unsigned NOT NULL,
  `lot_number` varchar(100) NOT NULL,
  `qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sdil_delivery` (`sales_delivery_id`),
  KEY `idx_sdil_item` (`sales_delivery_item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sales_delivery_item_serials` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `sales_delivery_id` bigint unsigned NOT NULL,
  `sales_delivery_item_id` bigint unsigned NOT NULL,
  `serial_id` bigint unsigned NOT NULL,
  `serial_number` varchar(100) NOT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sdis_delivery` (`sales_delivery_id`),
  KEY `idx_sdis_item` (`sales_delivery_item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sales_delivery_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `sales_delivery_id` bigint unsigned NOT NULL,
  `sales_order_item_id` bigint unsigned DEFAULT NULL,
  `product_id` bigint unsigned NOT NULL,
  `description` text,
  `dispatched_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `uom_code` varchar(20) DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_sdi_delivery` (`sales_delivery_id`),
  KEY `idx_sdi_so_item` (`sales_order_item_id`),
  KEY `idx_sdi_product` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sales_order_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `sales_order_id` bigint unsigned NOT NULL,
  `log_type` enum('created','updated_details','updated_line_items','status_changed','dn_created','dn_updated','dn_status_changed','email_sent','return_created','return_updated','return_status_changed') NOT NULL,
  `title` varchar(255) NOT NULL,
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_soh_order` (`sales_order_id`),
  KEY `idx_soh_company` (`company_id`),
  KEY `idx_event` (`log_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sales_order_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `sales_order_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `description` text,
  `ordered_qty` decimal(15,4) NOT NULL DEFAULT '1.0000',
  `delivered_qty` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `product_uom_id` bigint unsigned DEFAULT NULL,
  `uom_code` varchar(20) DEFAULT NULL,
  `unit_price` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_info` json DEFAULT NULL,
  `order_discount_allocated` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `taxable_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `tax_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `tax_info` json DEFAULT NULL,
  `line_total` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `line_status` enum('pending','partial','fulfilled') NOT NULL DEFAULT 'pending',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_soi_order` (`sales_order_id`),
  KEY `idx_soi_product` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sales_orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `so_number` varchar(50) NOT NULL,
  `customer_id` bigint unsigned NOT NULL,
  `lead_id` bigint unsigned DEFAULT NULL,
  `origin_type` enum('quotation','order') NOT NULL DEFAULT 'order',
  `reference` varchar(100) DEFAULT NULL,
  `salesperson_id` bigint unsigned DEFAULT NULL,
  `price_list_id` bigint unsigned DEFAULT NULL,
  `location_id` bigint unsigned NOT NULL,
  `order_date` date DEFAULT NULL,
  `quote_date` date DEFAULT NULL,
  `valid_until` date DEFAULT NULL,
  `quote_sent` tinyint(1) NOT NULL DEFAULT '0',
  `quote_sent_at` datetime DEFAULT NULL,
  `converted_at` datetime DEFAULT NULL,
  `expected_delivery_date` date DEFAULT NULL,
  `payment_term_id` bigint unsigned DEFAULT NULL,
  `payment_terms` varchar(100) DEFAULT NULL,
  `delivery_type` enum('pickup','ship') NOT NULL DEFAULT 'pickup',
  `status` enum('draft','confirmed','in_progress','cancelled','partially_dispatched','dispatched','partially_delivered','delivered') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'draft',
  `billing_address_snapshot` text COMMENT 'JSON snapshot of billing address at time of order',
  `shipping_address_snapshot` text COMMENT 'JSON snapshot of shipping address at time of order',
  `subtotal` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `item_discount_total` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `subtotal_after_item_discount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `order_discount_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_total` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_info` json DEFAULT NULL,
  `tax_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `round_off_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `grand_total` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `adjustment_label` varchar(255) DEFAULT NULL,
  `adjustment_amount` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `notes` text,
  `internal_notes` text,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_so_number` (`company_id`,`so_number`),
  KEY `idx_so_company` (`company_id`),
  KEY `idx_so_customer` (`customer_id`),
  KEY `idx_so_status` (`status`),
  KEY `idx_so_order_date` (`order_date`),
  KEY `idx_lead_id` (`lead_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `sequences` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `sequence_key` varchar(50) NOT NULL,
  `pattern` varchar(20) DEFAULT NULL,
  `padding` int NOT NULL DEFAULT '7',
  `last_number` bigint unsigned NOT NULL DEFAULT '0',
  `reset_period` enum('none','monthly','yearly') NOT NULL DEFAULT 'none',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_sequence_key` (`sequence_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `subscription_plans` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `slug` varchar(50) NOT NULL,
  `description` text,
  `max_modules` tinyint unsigned DEFAULT NULL,
  `free_users_included` tinyint unsigned NOT NULL DEFAULT '3',
  `base_price_monthly` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `extra_user_price_monthly` decimal(15,4) NOT NULL DEFAULT '0.0000',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `subscription_seat_events` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `subscription_id` bigint unsigned NOT NULL,
  `event_type` enum('add','remove') NOT NULL,
  `seats_before` tinyint unsigned NOT NULL,
  `seats_after` tinyint unsigned NOT NULL,
  `effective_at` datetime NOT NULL,
  `period_start` datetime NOT NULL,
  `period_end` datetime NOT NULL,
  `prorated_amount` decimal(15,4) DEFAULT NULL,
  `triggered_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_subscription` (`subscription_id`),
  CONSTRAINT `fk_sse_subscription` FOREIGN KEY (`subscription_id`) REFERENCES `company_subscriptions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `taxes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `tax_type` enum('percentage','fixed') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'percentage',
  `rate` decimal(8,4) NOT NULL DEFAULT '0.0000',
  `price_included` tinyint(1) NOT NULL DEFAULT '0',
  `apply_on` enum('purchase','sale','both') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'both',
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `description` varchar(255) DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_company_tax_code` (`company_id`,`code`),
  KEY `idx_company_id` (`company_id`),
  KEY `idx_is_active` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `team_members` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `team_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_team_user` (`team_id`,`user_id`),
  KEY `idx_team` (`team_id`),
  KEY `idx_user` (`user_id`),
  CONSTRAINT `fk_tm_team` FOREIGN KEY (`team_id`) REFERENCES `teams` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_tm_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `teams` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `test_table` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `uoms` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(10) NOT NULL,
  `allow_decimal` tinyint(1) NOT NULL DEFAULT '1',
  `status` enum('active','inactive') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active',
  `created_at` datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `user_roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_user_role` (`user_id`,`role_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_company` (`company_id`),
  KEY `fk_ur_role` (`role_id`),
  CONSTRAINT `fk_ur_role` FOREIGN KEY (`role_id`) REFERENCES `company_roles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ur_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `first_name` varchar(100) NOT NULL DEFAULT '',
  `last_name` varchar(100) DEFAULT NULL,
  `name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `email` varchar(191) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `phone` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `status` enum('active','inactive','banned','pending') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'active',
  `is_company` tinyint(1) NOT NULL DEFAULT '0',
  `email_verified_at` datetime DEFAULT NULL,
  `email_verification_token` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `email_verification_expires_at` datetime DEFAULT NULL,
  `last_login_at` datetime DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `vendor_addresses` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `vendor_id` bigint unsigned NOT NULL,
  `address_type` enum('billing','shipping','registered','branch','other') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `attention` varchar(255) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `address_line1` text NOT NULL,
  `address_line2` text,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_vendor` (`vendor_id`),
  KEY `idx_type` (`address_type`),
  KEY `idx_default` (`is_default`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `vendor_contacts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `vendor_id` bigint unsigned NOT NULL,
  `salutation` varchar(20) DEFAULT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `role` varchar(100) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vendor` (`vendor_id`),
  KEY `idx_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `vendors` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `vendor_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT NULL,
  `vendor_type` enum('company','person') NOT NULL DEFAULT 'company',
  `legal_name` varchar(255) NOT NULL,
  `display_name` varchar(255) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `website` varchar(255) DEFAULT NULL,
  `pan` varchar(20) DEFAULT NULL,
  `gstin` varchar(20) DEFAULT NULL,
  `currency_code` char(3) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'INR',
  `payment_term_id` bigint unsigned DEFAULT NULL,
  `notes` text,
  `status` enum('active','inactive','blocked','archived') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'active',
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_company_vendor_code` (`company_id`,`vendor_code`),
  KEY `idx_company_id` (`company_id`),
  KEY `idx_vendor_type` (`vendor_type`),
  KEY `idx_legal_name` (`legal_name`(250)),
  KEY `idx_display_name` (`display_name`(250)),
  KEY `idx_email` (`email`),
  KEY `idx_status` (`status`),
  KEY `idx_payment_term` (`payment_term_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `webhook_integrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `company_id` int unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `source` varchar(50) NOT NULL COMMENT 'e.g. indiamart, justdial, wordpress',
  `token` varchar(64) NOT NULL COMMENT 'company-level secret token embedded in the webhook URL',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` int unsigned NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_token_source` (`token`,`source`),
  KEY `idx_token` (`token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `webhook_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `integration_id` int unsigned DEFAULT NULL COMMENT 'NULL when token does not match any integration',
  `company_id` int unsigned DEFAULT NULL,
  `source` varchar(50) NOT NULL,
  `token` varchar(64) NOT NULL,
  `http_method` varchar(10) NOT NULL,
  `headers` json DEFAULT NULL COMMENT 'sanitised inbound request headers',
  `raw_payload` longtext COMMENT 'exact body as received',
  `parsed_payload` json DEFAULT NULL COMMENT 'normalised payload after source adapter runs',
  `status` enum('received','processing','processed','retrying','failed','ignored') NOT NULL DEFAULT 'received',
  `failure_reason` text,
  `ip_address` varchar(45) DEFAULT NULL,
  `received_at` datetime NOT NULL,
  `processed_at` datetime DEFAULT NULL,
  `attempts` tinyint unsigned NOT NULL DEFAULT '0',
  `retry_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_integration` (`integration_id`),
  KEY `idx_company_source` (`company_id`,`source`),
  KEY `idx_status` (`status`),
  KEY `idx_received_at` (`received_at`),
  KEY `idx_retry` (`status`,`retry_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- ============================================================
-- Returns module
-- ============================================================

CREATE TABLE `returns` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `received_location_id` bigint unsigned NOT NULL,
  `return_number` varchar(50) NOT NULL,
  `return_type` enum('customer','vendor') NOT NULL DEFAULT 'customer',
  `reference_type` varchar(50) NOT NULL,
  `reference_id` bigint unsigned NOT NULL,
  `party_type` enum('customer','vendor') DEFAULT NULL,
  `party_id` bigint unsigned DEFAULT NULL,
  `return_date` date NOT NULL,
  `status` enum('draft','in_transit','received','cancelled') NOT NULL DEFAULT 'draft',
  `notes` text DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `received_by` bigint unsigned DEFAULT NULL,
  `received_at` datetime DEFAULT NULL,
  `cancelled_by` bigint unsigned DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_return_no` (`company_id`,`return_number`),
  KEY `idx_company` (`company_id`),
  KEY `idx_status` (`status`),
  KEY `idx_party` (`party_type`,`party_id`),
  KEY `idx_reference` (`reference_type`,`reference_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `return_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `return_id` bigint unsigned NOT NULL,
  `reference_item_id` bigint unsigned DEFAULT NULL,
  `product_id` bigint unsigned NOT NULL,
  `product_uom_id` bigint unsigned DEFAULT NULL,
  `uom_code` varchar(20) DEFAULT NULL,
  `unit_price` decimal(15,4) DEFAULT NULL,
  `return_qty` decimal(15,4) NOT NULL,
  `return_disposition_id` bigint unsigned NOT NULL,
  `follow_up_status` enum('not_required','pending','completed') NOT NULL DEFAULT 'not_required',
  `return_reason_id` bigint unsigned DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_return` (`return_id`),
  KEY `idx_product` (`product_id`),
  KEY `idx_ref_item` (`reference_item_id`),
  KEY `idx_disposition` (`return_disposition_id`),
  KEY `idx_follow_up` (`follow_up_status`),
  KEY `idx_reason` (`return_reason_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `return_item_serials` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `return_id` bigint unsigned NOT NULL,
  `return_item_id` bigint unsigned NOT NULL,
  `serial_id` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_return_item_serial` (`return_item_id`,`serial_id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_serial` (`serial_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `return_item_lots` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `return_id` bigint unsigned NOT NULL,
  `return_item_id` bigint unsigned NOT NULL,
  `lot_id` bigint unsigned NOT NULL,
  `quantity` decimal(15,4) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_return_item` (`return_item_id`),
  KEY `idx_lot` (`lot_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `return_dispositions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `bucket` enum('unrestricted','quality','blocked','scrap') NOT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `sort_order` int NOT NULL DEFAULT '0',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_disposition` (`company_id`,`name`),
  KEY `idx_company` (`company_id`),
  KEY `idx_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `return_reasons` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `sort_order` int NOT NULL DEFAULT '0',
  `created_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_reason` (`company_id`,`name`),
  KEY `idx_company` (`company_id`),
  KEY `idx_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


CREATE TABLE `return_history` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `return_id` bigint unsigned NOT NULL,
  `log_type` enum('created','updated_details','updated_line_items','status_changed','received','cancelled') NOT NULL,
  `title` varchar(255) NOT NULL,
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id` bigint unsigned DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_by` bigint unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_return` (`return_id`),
  KEY `idx_event` (`log_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


ALTER TABLE `inv_stock_movements`
MODIFY COLUMN `movement_type` enum(
  'adjust_in','adjust_out','transfer_in','transfer_out',
  'purchase_receipt','sale','dn_cancelled','dn_returned',
  'cust_return','cust_return_blocked','cust_return_quality','cust_return_scrap',
  'return_to_supplier',
  'mo_issue','mo_produce','mo_return','scrap',
  'to_blocked','from_blocked','to_quality','from_quality',
  'blocked_to_quality','quality_to_blocked'
) NOT NULL;


-- Returns feature seed (run once to enable in RBAC)
-- Mapped under the Sales module â€” customer returns are a Sales-side feature.
-- When vendor returns are added, seed a separate feature mapped to the Purchasing module.

-- features.module_id must point to the primary module (sales) for the permissions grid to include it
INSERT INTO `features` (`module_id`, `key`, `name`, `description`, `route`, `route_type`, `is_active`, `access_level`, `sort_order`)
SELECT m.id, 'sales_returns', 'Returns', 'Customer return management', '/sales/returns', 'both', 1, 'public', 70
FROM `modules` m WHERE m.`key` = 'sales';

-- Map the feature to the Sales module so it appears in the Sales section of the permissions drawer
INSERT INTO `module_feature_map` (`module_id`, `feature_id`, `display_name`)
SELECT m.id, f.id, 'Returns'
FROM `modules` m
JOIN `features` f ON f.`key` = 'sales_returns'
WHERE m.`key` = 'sales';

-- Seed permission actions â€” these rows drive the checkboxes in the permissions drawer
INSERT INTO `permissions` (`feature_id`, `action`, `label`)
SELECT f.id, a.action, a.label
FROM `features` f
CROSS JOIN (
    SELECT 'read'    AS action, 'Read'    AS label UNION ALL
    SELECT 'write',             'Write'            UNION ALL
    SELECT 'delete',            'Delete'           UNION ALL
    SELECT 'cancel',            'Cancel'           UNION ALL
    SELECT 'receive',           'Receive'
) a
WHERE f.`key` = 'sales_returns';


ALTER TABLE `inv_serial_history`
MODIFY COLUMN `log_type` enum(
  'created','reserved','reservation_released',
  'mo_issued','mo_consumed','mo_returned','mo_scrapped',
  'produced','dispatched','dn_cancelled','dn_returned',
  'received','return_to_supplier',
  'cust_returned','cust_returned_blocked','cust_returned_quality','cust_returned_scrap',
  'to_blocked','from_blocked','to_quality','from_quality',
  'blocked_to_quality','quality_to_blocked',
  'location_moved','adjustment_in','adjustment_out',
  'consumed','returned_to_stock','scrapped','status_changed','lost','repair'
) NOT NULL;


-- Seed default return dispositions for existing companies
-- INSERT IGNORE relies on uq_company_disposition (company_id, name) unique key
INSERT IGNORE INTO `return_dispositions` (`company_id`, `name`, `bucket`, `is_default`, `is_active`, `sort_order`, `created_by`)
SELECT c.id, d.name, d.bucket, d.is_default, 1, d.sort_order, NULL
FROM `companies` c
CROSS JOIN (
    SELECT 'Restock'             AS name, 'unrestricted' AS bucket, 1 AS is_default, 1 AS sort_order UNION ALL
    SELECT 'Quality Inspection',          'quality',                0,                2               UNION ALL
    SELECT 'Blocked Stock',               'blocked',                0,                3               UNION ALL
    SELECT 'Scrap',                       'scrap',                  0,                4
) d
WHERE c.status = 'active';


-- Seed default return reasons for existing companies
-- NOT EXISTS guard used since return_reasons has no unique key on (company_id, name)
INSERT INTO `return_reasons` (`company_id`, `name`, `is_default`, `is_active`, `sort_order`, `created_by`)
SELECT c.id, r.name, r.is_default, 1, r.sort_order, NULL
FROM `companies` c
CROSS JOIN (
    SELECT 'Wrong Item Delivered'   AS name, 1 AS is_default, 1 AS sort_order UNION ALL
    SELECT 'Damaged in Transit',             0,                2               UNION ALL
    SELECT 'Defective Product',              0,                3               UNION ALL
    SELECT 'Customer Changed Mind',          0,                4               UNION ALL
    SELECT 'Excess Quantity',                0,                5               UNION ALL
    SELECT 'Not as Described',               0,                6
) r
WHERE c.status = 'active'
  AND NOT EXISTS (
      SELECT 1 FROM `return_reasons` rr
      WHERE rr.company_id = c.id AND rr.name = r.name
  );


-- Add return log types to sales_order_history
ALTER TABLE `sales_order_history`
  MODIFY COLUMN `log_type` enum(
    'created','updated_details','updated_line_items','status_changed',
    'dn_created','dn_updated','dn_status_changed','email_sent',
    'return_created','return_updated','return_status_changed'
  ) NOT NULL;

-- Allow NULL disposition for non-stock-tracked products on return items
ALTER TABLE `return_items`
  MODIFY COLUMN `return_disposition_id` bigint unsigned DEFAULT NULL;


-- Product name/SKU snapshot + returned qty counter on SO items
ALTER TABLE `sales_order_items`
  ADD COLUMN `product_name` varchar(255) DEFAULT NULL AFTER `product_id`,
  ADD COLUMN `product_sku`  varchar(100) DEFAULT NULL AFTER `product_name`,
  ADD COLUMN `returned_qty` decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `delivered_qty`;

-- Backfill snapshot from products for all existing rows
UPDATE `sales_order_items` soi
JOIN `products` p ON p.id = soi.product_id
SET soi.product_name = p.name,
    soi.product_sku  = p.sku;

-- Return amount columns on return_items (effective per-unit credit + tax breakdown)
ALTER TABLE `return_items`
  ADD COLUMN `product_name`    varchar(255) DEFAULT NULL AFTER `unit_price`,
  ADD COLUMN `product_sku`     varchar(100) DEFAULT NULL AFTER `product_name`,
  ADD COLUMN `taxable_amount`  decimal(15,4) DEFAULT '0.0000' AFTER `product_sku`,
  ADD COLUMN `tax_amount`      decimal(15,4) DEFAULT '0.0000' AFTER `taxable_amount`,
  ADD COLUMN `line_total`      decimal(15,4) DEFAULT '0.0000' AFTER `tax_amount`;

-- Backfill return_items.product_name from products (sku will be NULL for legacy rows â€” acceptable)
UPDATE `return_items` ri
JOIN `products` p ON p.id = ri.product_id
SET ri.product_name = p.name,
    ri.product_sku  = p.sku;

-- Return aggregate columns on sales_orders header
ALTER TABLE `sales_orders`
  ADD COLUMN `returned_subtotal`    decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `grand_total`,
  ADD COLUMN `returned_tax_amount`  decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `returned_subtotal`,
  ADD COLUMN `returned_grand_total` decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `returned_tax_amount`;

-- Move product_name and product_sku to appear immediately after product_id in return_items
ALTER TABLE `return_items`
  MODIFY COLUMN `product_name` varchar(255) DEFAULT NULL AFTER `product_id`,
  MODIFY COLUMN `product_sku`  varchar(100) DEFAULT NULL AFTER `product_name`;

-- Add follow_up log type to return_history
ALTER TABLE `return_history`
  MODIFY COLUMN `log_type` enum('created','updated_details','updated_line_items','status_changed','received','cancelled','follow_up') NOT NULL;

-- Track how much qty has been follow-up processed (enables partial processing)
ALTER TABLE `return_items`
  ADD COLUMN `follow_up_processed_qty` decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `follow_up_status`;

-- Reorder columns: move product_uom_id and uom_code after description in sales_order_items
ALTER TABLE `sales_order_items`
  MODIFY COLUMN `product_uom_id` bigint unsigned DEFAULT NULL AFTER `description`,
  MODIFY COLUMN `uom_code` varchar(20) DEFAULT NULL AFTER `product_uom_id`;

-- Add product_name/sku snapshot to purchase_order_items; move ordered_qty just before received_qty
ALTER TABLE `purchase_order_items`
  ADD COLUMN `product_name` varchar(255) DEFAULT NULL AFTER `product_id`,
  ADD COLUMN `product_sku`  varchar(100) DEFAULT NULL AFTER `product_name`,
  MODIFY COLUMN `ordered_qty` decimal(15,2) NOT NULL AFTER `uom_code`;

-- Backfill snapshots from products table
UPDATE `purchase_order_items` poi
JOIN `products` p ON p.id = poi.product_id
SET poi.product_name = p.name,
    poi.product_sku  = p.sku;

-- Add product_name/sku snapshot to manufacturing_orders (finished goods product)
ALTER TABLE `manufacturing_orders`
  ADD COLUMN `product_name` varchar(255) DEFAULT NULL AFTER `product_id`,
  ADD COLUMN `product_sku`  varchar(100) DEFAULT NULL AFTER `product_name`;

UPDATE `manufacturing_orders` mo
JOIN `products` p ON p.id = mo.product_id
SET mo.product_name = p.name,
    mo.product_sku  = p.sku;

-- Add product_name/sku snapshot to manufacturing_order_material_items; move planned_qty and actual_qty after uom_code
ALTER TABLE `manufacturing_order_material_items`
  ADD COLUMN `product_name` varchar(255) DEFAULT NULL AFTER `product_id`,
  ADD COLUMN `product_sku`  varchar(100) DEFAULT NULL AFTER `product_name`,
  MODIFY COLUMN `planned_qty` decimal(15,4) NOT NULL AFTER `uom_code`,
  MODIFY COLUMN `actual_qty`  decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `planned_qty`;

UPDATE `manufacturing_order_material_items` mi
JOIN `products` p ON p.id = mi.product_id
SET mi.product_name = p.name,
    mi.product_sku  = p.sku;

-- ============================================================
-- Tax foundation: classification on product_masters, tax_treatment
-- on taxes, rename product_taxes, classification snapshot on
-- SO/PO items, taxable_amount gap fix on purchase_order_items
-- ============================================================

-- Product master: tax classification type + code
ALTER TABLE `product_masters`
  ADD COLUMN `tax_classification_type` varchar(20) DEFAULT NULL AFTER `type`,
  ADD COLUMN `tax_classification_code` varchar(50) DEFAULT NULL AFTER `tax_classification_type`;

-- Taxes: add treatment enum (standard/exempt/zero_rated/reverse_charge)
ALTER TABLE `taxes`
  ADD COLUMN `tax_treatment` ENUM('standard','exempt','zero_rated','reverse_charge') NOT NULL DEFAULT 'standard' AFTER `rate`;

-- Rename product_taxes to product_default_taxes
RENAME TABLE `product_taxes` TO `product_default_taxes`;

-- SO items: add classification snapshot columns after product_sku
ALTER TABLE `sales_order_items`
  ADD COLUMN `tax_classification_type` varchar(20) DEFAULT NULL AFTER `product_sku`,
  ADD COLUMN `tax_classification_code` varchar(50) DEFAULT NULL AFTER `tax_classification_type`;

-- PO items: add classification snapshot columns after product_sku;
-- also add taxable_amount (was missing, SO items already had it)
ALTER TABLE `purchase_order_items`
  ADD COLUMN `tax_classification_type` varchar(20) DEFAULT NULL AFTER `product_sku`,
  ADD COLUMN `tax_classification_code` varchar(50) DEFAULT NULL AFTER `tax_classification_type`,
  ADD COLUMN `taxable_amount` decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `unit_price`;

-- Phase 2: remove apply_on from taxes â€” context (sale/purchase) now lives
-- entirely on product_default_taxes.apply_on; taxes table is a pure definition
ALTER TABLE `taxes` DROP COLUMN `apply_on`;

-- ============================================================
-- PO â†” SO Parity: schema changes (branch: tax-engine, 2026-06-25)
-- ============================================================

-- 1.1 purchase_orders: add financial totals, payment_term_id, vendor address
--     snapshot, internal_notes, adjustment, round-off
ALTER TABLE `purchase_orders`
  ADD COLUMN `payment_term_id`              bigint unsigned DEFAULT NULL            AFTER `payment_terms`,
  ADD COLUMN `vendor_address_snapshot`      json DEFAULT NULL                       AFTER `delivery_address_snapshot`,
  ADD COLUMN `internal_notes`               text DEFAULT NULL                       AFTER `notes`,
  ADD COLUMN `subtotal`                     decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `internal_notes`,
  ADD COLUMN `item_discount_total`          decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `subtotal`,
  ADD COLUMN `subtotal_after_item_discount` decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `item_discount_total`,
  ADD COLUMN `order_discount_amount`        decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `subtotal_after_item_discount`,
  ADD COLUMN `discount_total`               decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `order_discount_amount`,
  ADD COLUMN `discount_info`                json DEFAULT NULL                       AFTER `discount_total`,
  ADD COLUMN `tax_amount`                   decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `discount_info`,
  ADD COLUMN `round_off_amount`             decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `tax_amount`,
  ADD COLUMN `grand_total`                  decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `round_off_amount`,
  ADD COLUMN `adjustment_label`             varchar(255)  DEFAULT NULL              AFTER `grand_total`,
  ADD COLUMN `adjustment_amount`            decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `adjustment_label`;

-- 1.2 purchase_order_items: precision fixes (ordered_qty, received_qty,
--     conversion_factor_snapshot) + new columns (order_discount_allocated, line_status)
ALTER TABLE `purchase_order_items`
  MODIFY COLUMN `ordered_qty`                decimal(15,4) NOT NULL,
  MODIFY COLUMN `received_qty`               decimal(15,4) NOT NULL DEFAULT '0.0000',
  MODIFY COLUMN `conversion_factor_snapshot` decimal(18,4) NOT NULL,
  ADD COLUMN `order_discount_allocated`      decimal(15,4) NOT NULL DEFAULT '0.0000' AFTER `taxable_amount`,
  ADD COLUMN `line_status`                   enum('pending','partial','fulfilled') NOT NULL DEFAULT 'pending' AFTER `line_total`;

-- 1.3 purchase_order_grn_items: match precision to PO items
ALTER TABLE `purchase_order_grn_items`
  MODIFY COLUMN `ordered_qty`  decimal(15,4) NOT NULL,
  MODIFY COLUMN `received_qty` decimal(15,4) NOT NULL,
  MODIFY COLUMN `rejected_qty` decimal(15,4) NOT NULL DEFAULT '0.0000';

-- 1.4 Backfill existing purchase_orders header totals from line items
UPDATE `purchase_orders` po
SET
  po.subtotal = (
    SELECT COALESCE(SUM(poi.ordered_qty * poi.unit_price), 0)
    FROM purchase_order_items poi WHERE poi.purchase_order_id = po.id
  ),
  po.item_discount_total = (
    SELECT COALESCE(SUM(poi.discount_amount), 0)
    FROM purchase_order_items poi WHERE poi.purchase_order_id = po.id
  ),
  po.tax_amount = (
    SELECT COALESCE(SUM(poi.tax_amount), 0)
    FROM purchase_order_items poi WHERE poi.purchase_order_id = po.id
  ),
  po.grand_total = (
    SELECT COALESCE(SUM(poi.line_total), 0)
    FROM purchase_order_items poi WHERE poi.purchase_order_id = po.id
  );

UPDATE `purchase_orders`
SET subtotal_after_item_discount = subtotal - item_discount_total;

-- 1.5 Backfill line_status on existing purchase_order_items
UPDATE `purchase_order_items`
SET line_status =
  CASE
    WHEN received_qty >= ordered_qty AND ordered_qty > 0 THEN 'fulfilled'
    WHEN received_qty > 0 THEN 'partial'
    ELSE 'pending'
  END;

-- 2025-06-26: RFQ flow â€” add rfq_sent status to purchase_orders
ALTER TABLE `purchase_orders`
  MODIFY COLUMN `status` enum('draft','rfq_sent','confirmed','partially_received','received','cancelled') NOT NULL DEFAULT 'draft';
-- 2026-06-27: Document sequence reset period tracking
ALTER TABLE `sequences`
  ADD COLUMN `last_reset_year`  SMALLINT UNSIGNED NULL AFTER `reset_period`,
  ADD COLUMN `last_reset_month` TINYINT UNSIGNED  NULL AFTER `last_reset_year`;

-- 2026-07-01: Inventory costing â€” Phase 1 (Standard Price + AVCO)
-- products: live weighted-average cost (auto-updated on every incoming stock movement for AVCO; NULL for Standard)
ALTER TABLE `products`
  ADD COLUMN `current_cost` decimal(15,4) DEFAULT NULL AFTER `cost_price`;

-- sales_order_items: planned cost (snapshotted at SO confirmation) and actual cost (cached WAC from dispatches)
ALTER TABLE `sales_order_items`
  ADD COLUMN `planned_cost` decimal(15,4) DEFAULT NULL AFTER `line_total`,
  ADD COLUMN `actual_cost`  decimal(15,4) DEFAULT NULL AFTER `planned_cost`;

-- sales_delivery_items: unit cost at time of dispatch (snapshotted from products.current_cost)
ALTER TABLE `sales_delivery_items`
  ADD COLUMN `unit_cost` decimal(15,4) DEFAULT NULL AFTER `uom_code`;

-- inv_adjustments: unit cost entered by user during a manual stock-in adjustment
ALTER TABLE `inv_adjustments`
  ADD COLUMN `unit_cost` decimal(15,4) DEFAULT NULL AFTER `quantity`;

-- 2026-07-01: Reporting â€” feature_category column groups report features separately in the permissions UI
ALTER TABLE `features` ADD COLUMN `feature_category` VARCHAR(30) DEFAULT NULL AFTER `is_scopeable`;

-- 2026-07-01: Reporting â€” Profit Margin report feature (attached to Sales module)
INSERT INTO `features` (`module_id`, `key`, `name`, `description`, `route`, `route_type`, `is_active`, `access_level`, `is_scopeable`, `feature_category`, `sort_order`)
SELECT m.id, 'reporting_profit_margin', 'Profit Margin Report', 'Sales profit and margin analysis by product', '/reports/profit-margin', 'both', 1, 'public', 1, 'reporting', 80
FROM `modules` m WHERE m.`key` = 'sales';

-- Fix any existing row already inserted before this column was added
UPDATE `features` SET `is_scopeable` = 1, `feature_category` = 'reporting' WHERE `key` = 'reporting_profit_margin';

INSERT INTO `module_feature_map` (`module_id`, `feature_id`, `display_name`)
SELECT m.id, f.id, 'Profit Margin Report'
FROM `modules` m
JOIN `features` f ON f.`key` = 'reporting_profit_margin'
WHERE m.`key` = 'sales';

INSERT INTO `permissions` (`feature_id`, `action`, `label`)
SELECT f.id, 'read', 'View'
FROM `features` f WHERE f.`key` = 'reporting_profit_margin';


-- 2026-07-03: Add business_type to companies table
ALTER TABLE `companies` ADD COLUMN `business_type` VARCHAR(50) NULL AFTER `email`;
UPDATE `companies` SET `business_type` = 'general' WHERE `business_type` IS NULL;

-- 2026-07-10: Vendor Pricelist â€” vendor-specific product price rules
CREATE TABLE `vendor_product_prices` (
  `id`                  bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id`          bigint unsigned NOT NULL,
  `vendor_id`           bigint unsigned NOT NULL,
  `product_id`          bigint unsigned NOT NULL,
  `vendor_product_name` varchar(255)    DEFAULT NULL,
  `vendor_product_code` varchar(100)    DEFAULT NULL,
  `min_qty`             decimal(15,4)   NOT NULL DEFAULT '1.0000',
  `unit_price`          decimal(15,4)   NOT NULL,
  `discount_type`       enum('percentage','fixed') NOT NULL DEFAULT 'percentage',
  `discount_amount`     decimal(10,4)   NOT NULL DEFAULT '0.0000',
  `lead_time_days`      int unsigned    NOT NULL DEFAULT '1',
  `start_date`          date            DEFAULT NULL,
  `end_date`            date            DEFAULT NULL,
  `status`              enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_by`          bigint unsigned DEFAULT NULL,
  `created_at`          datetime        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`          datetime        DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_company_vendor`  (`company_id`, `vendor_id`),
  KEY `idx_company_product` (`company_id`, `product_id`),
  KEY `idx_lookup` (`company_id`, `vendor_id`, `product_id`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 2026-07-10: Vendor Pricelist â€” RBAC feature + permissions seed
INSERT INTO `features` (`module_id`, `key`, `name`, `description`, `route`, `route_type`, `is_active`, `access_level`, `sort_order`)
SELECT m.id, 'vendor_pricelists', 'Vendor Pricelist', 'Vendor product price rules', '/purchase/vendor-pricelist', 'both', 1, 'public', 60
FROM `modules` m WHERE m.`key` = 'purchasing';

INSERT INTO `module_feature_map` (`module_id`, `feature_id`, `display_name`)
SELECT m.id, f.id, 'Vendor Pricelist'
FROM `modules` m JOIN `features` f ON f.`key` = 'vendor_pricelists'
WHERE m.`key` = 'purchasing';

INSERT INTO `permissions` (`feature_id`, `action`, `label`)
SELECT f.id, a.action, a.label FROM `features` f
CROSS JOIN (
    SELECT 'read' AS action, 'View' AS label UNION ALL
    SELECT 'write', 'Write' UNION ALL
    SELECT 'delete', 'Delete'
) a WHERE f.`key` = 'vendor_pricelists';

-- 2026-07-10: Make lead_time_days nullable (optional field)
ALTER TABLE `vendor_product_prices` MODIFY COLUMN `lead_time_days` int unsigned DEFAULT NULL;

-- 2026-07-11: Email Configuration Feature â€” global SMTP + per-document email defaults

CREATE TABLE `company_email_settings` (
    `id`              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `company_id`      INT UNSIGNED NOT NULL UNIQUE,
    `smtp_host`       VARCHAR(255)  DEFAULT NULL,
    `smtp_port`       SMALLINT UNSIGNED DEFAULT 587,
    `smtp_encryption` ENUM('tls','ssl','none') DEFAULT 'tls',
    `smtp_username`   VARCHAR(255)  DEFAULT NULL,
    `smtp_password`   TEXT          DEFAULT NULL,
    `from_name`       VARCHAR(255)  DEFAULT NULL,
    `from_email`      VARCHAR(255)  DEFAULT NULL,
    `reply_to`        VARCHAR(255)  DEFAULT NULL,
    `updated_by`      BIGINT UNSIGNED DEFAULT NULL,
    `updated_at`      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE `company_email_doc_config` (
    `id`            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `company_id`    INT UNSIGNED NOT NULL,
    `document_type` VARCHAR(50)   NOT NULL,
    `pdf_template`  VARCHAR(100)  DEFAULT NULL,
    `from_mode`     ENUM('user','fixed') DEFAULT NULL,
    `from_name`     VARCHAR(255)  DEFAULT NULL,
    `from_email`    VARCHAR(255)  DEFAULT NULL,
    `email_subject` VARCHAR(500)  DEFAULT NULL,
    `email_cc`      VARCHAR(500)  DEFAULT NULL,
    `email_bcc`     VARCHAR(500)  DEFAULT NULL,
    `email_body`    MEDIUMTEXT    DEFAULT NULL,
    `updated_by`    BIGINT UNSIGNED DEFAULT NULL,
    `updated_at`    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `uq_company_doc` (`company_id`, `document_type`)
);

-- Add missing audit columns to existing tables (skip if creating fresh)
ALTER TABLE `company_email_settings`
    ADD COLUMN `updated_by` BIGINT UNSIGNED DEFAULT NULL AFTER `reply_to`,
    MODIFY COLUMN `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE `company_email_doc_config`
    ADD COLUMN `updated_by` BIGINT UNSIGNED DEFAULT NULL AFTER `email_body`,
    ADD COLUMN `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP AFTER `updated_by`;

-- Reseed company_email_doc_config with all columns populated correctly.
-- TRUNCATE first â€” previous partial migrations left incomplete rows.
TRUNCATE TABLE `company_email_doc_config`;

INSERT INTO `company_email_doc_config`
    (company_id, document_type, pdf_template, from_mode, from_name, from_email,
     email_subject, email_cc, email_bcc, email_body)
SELECT
    c.id,
    'purchase_order',
    COALESCE((SELECT cs.setting_value FROM company_settings cs WHERE cs.company_id = c.id AND cs.setting_key = 'po_pdf_template'), 'template_1'),
    NULL, NULL, NULL,
    'Purchase Order #{po_number} from {company_name}',
    NULL, NULL,
    'Dear {vendor_name},<br><br>Please find attached our Purchase Order <strong>#{po_number}</strong> for your reference.<br><br>Kindly confirm receipt and advise the expected delivery date at your earliest convenience.<br><br>If you have any questions, please do not hesitate to contact us.<br><br>Regards,<br>{company_name}'
FROM companies c;

INSERT INTO `company_email_doc_config`
    (company_id, document_type, pdf_template, from_mode, from_name, from_email,
     email_subject, email_cc, email_bcc, email_body)
SELECT
    c.id,
    'rfq',
    COALESCE((SELECT cs.setting_value FROM company_settings cs WHERE cs.company_id = c.id AND cs.setting_key = 'rfq_pdf_template'), 'template_1'),
    NULL, NULL, NULL,
    'Request for Quotation #{po_number} from {company_name}',
    NULL, NULL,
    'Dear {vendor_name},<br><br>We would like to request a quotation for the items listed in the attached document <strong>#{po_number}</strong>.<br><br>Please review the requirements and provide your best pricing, availability, and expected delivery timeline at your earliest convenience.<br><br>If you have any questions, please do not hesitate to contact us.<br><br>Regards,<br>{company_name}'
FROM companies c;

INSERT INTO `company_email_doc_config`
    (company_id, document_type, pdf_template, from_mode, from_name, from_email,
     email_subject, email_cc, email_bcc, email_body)
SELECT
    c.id,
    'sales_order',
    COALESCE((SELECT cs.setting_value FROM company_settings cs WHERE cs.company_id = c.id AND cs.setting_key = 'so_pdf_template'), 'template_1'),
    NULL, NULL, NULL,
    CONCAT('{so_number} â€” {company_name}'),
    NULL, NULL,
    'Dear {customer_name},<br><br>Please find your sales order <strong>#{so_number}</strong> enclosed.<br><br>If you have any questions, please do not hesitate to contact us.<br><br>Regards,<br>{company_name}'
FROM companies c;

INSERT INTO `company_email_doc_config`
    (company_id, document_type, pdf_template, from_mode, from_name, from_email,
     email_subject, email_cc, email_bcc, email_body)
SELECT
    c.id,
    'quotation',
    COALESCE((SELECT cs.setting_value FROM company_settings cs WHERE cs.company_id = c.id AND cs.setting_key = 'so_pdf_template'), 'template_1'),
    NULL, NULL, NULL,
    'Quotation #{so_number} from {company_name}',
    NULL, NULL,
    'Dear {customer_name},<br><br>Please find your quotation <strong>#{so_number}</strong> enclosed.<br><br>If you have any questions, please do not hesitate to contact us.<br><br>Regards,<br>{company_name}'
FROM companies c;

-- 2026-07-11: Add missing confirm + send_email permission rows for purchase_orders feature
-- Without these rows no role can ever be granted these actions through the UI,
-- and canDo('purchase_orders', 'confirm'/'send_email') always returns false for non-owners.
INSERT IGNORE INTO `permissions` (`feature_id`, `action`, `label`)
SELECT f.id, a.action, a.label
FROM `features` f
CROSS JOIN (
    SELECT 'confirm'    AS action, 'Confirm'    AS label UNION ALL
    SELECT 'send_email',           'Email'
) a
WHERE f.`key` = 'purchase_orders';

-- 2026-07-13: Migrate all pdf_template references from template_2 to template_1
-- template_2 design is now consolidated into template_1 (old template_2 files removed)
UPDATE `company_email_doc_config` SET `pdf_template` = 'template_1' WHERE `pdf_template` = 'template_2';

-- 2026-07-13: Backfill pdf_template for quotation rows that have no value set
-- (quotation rows existed from earlier backfill but pdf_template was not seeded separately)
UPDATE `company_email_doc_config` SET `pdf_template` = 'template_1'
    WHERE `document_type` = 'quotation' AND (`pdf_template` IS NULL OR `pdf_template` = '');

-- =============================================================================
-- 2026-07-14: Location â†’ Warehouse rename
-- Renames company_locations â†’ warehouses, all location_id columns â†’ warehouse_id,
-- trims warehouse type enum, adds company_location_id FK stub for future org/branch concept,
-- creates new company_locations table for organizational sites,
-- and seeds one default company_location + links warehouses per existing company.
-- =============================================================================

-- Step 1: Fix existing data before altering enum (remove types being dropped)
UPDATE `company_locations` SET `type` = 'warehouse' WHERE `type` IN ('head_office','branch','customer_site','vendor_site');
UPDATE `company_locations` SET `name` = 'Main' WHERE `name` = 'Main Office';

-- Step 2: Rename table
RENAME TABLE `company_locations` TO `warehouses`;

-- Step 3: Modify warehouses table structure
ALTER TABLE `warehouses` CHANGE COLUMN `is_main` `is_default` tinyint(1) NOT NULL DEFAULT 0;
ALTER TABLE `warehouses` MODIFY COLUMN `type` enum('warehouse','store','factory','workshop','virtual') NOT NULL DEFAULT 'warehouse';
ALTER TABLE `warehouses`
  ADD COLUMN `company_location_id` bigint unsigned DEFAULT NULL AFTER `company_id`,
  ADD KEY `idx_warehouses_company_location` (`company_location_id`);

-- Step 4: Rename location_id columns in all dependent tables
-- 4a: Drop FK on inv_product_stock before renaming (only explicit FK referencing company_locations)
ALTER TABLE `inv_product_stock` DROP FOREIGN KEY `fk_inventory_stock_location`;

-- 4b: Rename columns
ALTER TABLE `inv_adjustments`              RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `inv_lot_stock`                RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `inv_product_stock`            RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `inv_serial_stock`             RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `inv_stock_allocations`        RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `inv_stock_movements`          RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `sales_orders`                 RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `sales_deliveries`             RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `purchase_orders`              RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `purchase_orders`              RENAME COLUMN `receiving_location_id`   TO `receiving_warehouse_id`;
ALTER TABLE `purchase_order_grns`          RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `purchase_order_grn_movements` RENAME COLUMN `location_id`             TO `warehouse_id`;
ALTER TABLE `manufacturing_orders`         RENAME COLUMN `source_location_id`      TO `source_warehouse_id`;
ALTER TABLE `manufacturing_orders`         RENAME COLUMN `destination_location_id` TO `destination_warehouse_id`;
ALTER TABLE `manufacturing_order_outputs`  RENAME COLUMN `destination_location_id` TO `destination_warehouse_id`;
ALTER TABLE `returns`                      RENAME COLUMN `received_location_id`     TO `received_warehouse_id`;

-- 4c: Re-add FK on inv_product_stock pointing to renamed warehouses table
ALTER TABLE `inv_product_stock`
  ADD CONSTRAINT `fk_inv_product_stock_warehouse`
  FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses` (`id`) ON DELETE CASCADE;

-- Step 5: Update RBAC feature key
UPDATE `features` SET `key` = 'company_warehouses' WHERE `key` = 'company_locations';

-- Step 6: Create new company_locations table (organizational site/branch concept â€” hidden for now)
CREATE TABLE `company_locations` (
  `id`            bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id`    bigint unsigned NOT NULL,
  `name`          varchar(255) NOT NULL,
  `code`          varchar(50) DEFAULT NULL,
  `address_line1` varchar(255) DEFAULT NULL,
  `address_line2` varchar(255) DEFAULT NULL,
  `city`          varchar(100) DEFAULT NULL,
  `state`         varchar(100) DEFAULT NULL,
  `country`       varchar(100) DEFAULT NULL,
  `zip`           varchar(10) DEFAULT NULL,
  `gstin`         varchar(20) DEFAULT NULL,
  `phone`         varchar(20) DEFAULT NULL,
  `email`         varchar(255) DEFAULT NULL,
  `is_default`    tinyint(1) NOT NULL DEFAULT 0,
  `status`        enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at`    datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company_locations_company` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Step 7: Seed one "Default" company_location per existing company using company address data
INSERT INTO `company_locations` (`company_id`, `name`, `city`, `state`, `country`, `zip`, `address_line1`, `gstin`, `phone`, `email`, `is_default`, `status`, `created_at`, `updated_at`)
SELECT `id`, 'Default', `city`, `state`, `country`, `zipcode`, `address`, `gstin`, `phone`, `email`, 1, 'active', NOW(), NOW()
FROM `companies`;

-- Step 8: Link each warehouse to its company's default company_location
UPDATE `warehouses` w
JOIN `company_locations` cl ON cl.`company_id` = w.`company_id` AND cl.`is_default` = 1
SET w.`company_location_id` = cl.`id`;

-- =============================================================================
-- 2026-07-14: Rename warehouses â†’ inv_warehouses (align with inv_* table convention)
-- =============================================================================
ALTER TABLE `inv_product_stock` DROP FOREIGN KEY `fk_inv_product_stock_warehouse`;
RENAME TABLE `warehouses` TO `inv_warehouses`;
ALTER TABLE `inv_product_stock`
  ADD CONSTRAINT `fk_inv_product_stock_warehouse`
  FOREIGN KEY (`warehouse_id`) REFERENCES `inv_warehouses` (`id`) ON DELETE CASCADE;

-- =============================================================================
-- 2026-07-14: Fix is_main â†’ is_default column on inv_warehouses
-- The CHANGE COLUMN step from the earlier migration may not have applied.
-- Run SHOW COLUMNS FROM inv_warehouses LIKE 'is%'; to check which applies:
--   â€¢ If is_main exists â†’ run the CHANGE COLUMN statement
--   â€¢ If neither exists â†’ run the ADD COLUMN statement
-- =============================================================================
-- Option A: rename existing is_main column
ALTER TABLE `inv_warehouses` CHANGE COLUMN `is_main` `is_default` tinyint(1) NOT NULL DEFAULT 0;
-- Option B: add fresh if neither column exists (comment out Option A and use this instead)
-- ALTER TABLE `inv_warehouses` ADD COLUMN `is_default` tinyint(1) NOT NULL DEFAULT 0;

-- Fix enumâ†’tinyint value corruption: MySQL stores enum('0','1') as index 1/2 internally.
-- After CHANGE COLUMN to tinyint, '1' (default flag) became 2 and '0' became 1.
-- This corrects them to proper boolean 0/1 values.
UPDATE `inv_warehouses` SET `is_default` = CASE WHEN `is_default` = 2 THEN 1 ELSE 0 END;

-- Rename feature key from company_warehouses to inventory_warehouses
-- (warehouses moved from Manage > Company to Manage > Inventory; URL changed to /inv/warehouses/)
UPDATE `features` SET `key` = 'inventory_warehouses' WHERE `key` = 'company_warehouses';

-- 2026-07-15: Add cancel permission for purchase_receipts
-- purchase_orders already had cancel in the initial seed; this adds it to receipts
-- so roles can be granted cancel independently of write
INSERT IGNORE INTO `permissions` (`feature_id`, `action`, `label`)
SELECT f.id, 'cancel', 'Cancel' FROM `features` f WHERE f.`key` = 'purchase_receipts';

-- 2026-07-15: Add FK constraints to inv_serial_stock
-- inv_product_stock already had warehouse FK with CASCADE; inv_serial_stock was missing all FKs
ALTER TABLE `inv_serial_stock`
  ADD CONSTRAINT `fk_iss_warehouse` FOREIGN KEY (`warehouse_id`) REFERENCES `inv_warehouses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_iss_product`   FOREIGN KEY (`product_id`)   REFERENCES `products` (`id`)       ON DELETE CASCADE,
  ADD CONSTRAINT `fk_iss_serial`    FOREIGN KEY (`serial_id`)    REFERENCES `inv_serials` (`id`)    ON DELETE CASCADE;

-- =============================================================================
-- 2026-07-15: purchase_orders â€” replace warehouse_id with company_location_id
-- The old warehouse_id referenced inv_warehouses (inventory concept).
-- Replaced with company_location_id referencing company_locations (org/branch concept).
-- Auto-filled at PO creation from the company's default location; never user-supplied.
-- =============================================================================

-- Step 1: Rename column
ALTER TABLE `purchase_orders` RENAME COLUMN `warehouse_id` TO `company_location_id`;

-- Step 2: Backfill â€” convert old warehouse IDs to their parent company_location_id
UPDATE `purchase_orders` po
JOIN `inv_warehouses` w ON w.`id` = po.`company_location_id`
SET po.`company_location_id` = w.`company_location_id`
WHERE w.`company_location_id` IS NOT NULL;

-- Step 3: Swap index and add FK
ALTER TABLE `purchase_orders`
  DROP KEY `idx_location`,
  ADD KEY `idx_company_location` (`company_location_id`),
  ADD CONSTRAINT `fk_po_company_location` FOREIGN KEY (`company_location_id`) REFERENCES `company_locations` (`id`);

-- =============================================================================
-- 2026-07-16: sales_orders â€” rename warehouse_id â†’ source_warehouse_id + add company_location_id
-- source_warehouse_id (FK â†’ inv_warehouses): fulfillment warehouse, required, pre-filled with default
-- company_location_id (FK â†’ company_locations): org/branch, auto-filled at SO creation
-- =============================================================================

-- Step 1: Rename column
ALTER TABLE `sales_orders` RENAME COLUMN `warehouse_id` TO `source_warehouse_id`;

-- Step 2: Add company_location_id column
ALTER TABLE `sales_orders`
  ADD COLUMN `company_location_id` bigint unsigned DEFAULT NULL AFTER `company_id`;

-- Step 3: Backfill company_location_id from the company's default location
UPDATE `sales_orders` so
JOIN `company_locations` cl ON cl.`company_id` = so.`company_id` AND cl.`is_default` = 1
SET so.`company_location_id` = cl.`id`;

-- Step 4: Add index and FK for company_location_id
ALTER TABLE `sales_orders`
  ADD KEY `idx_so_company_location` (`company_location_id`),
  ADD CONSTRAINT `fk_so_company_location` FOREIGN KEY (`company_location_id`) REFERENCES `company_locations` (`id`);

-- 2026-07-17: inventory.multi_warehouse setting
-- Key: inventory.multi_warehouse | Values: '0' (disabled) | '1' (enabled)
-- New companies: seeded via seedDefaults() in Service_CompanySettings.
-- Existing companies: backfill below â€” INSERT IGNORE is safe to re-run.
INSERT IGNORE INTO `company_settings` (`company_id`, `setting_key`, `setting_value`, `updated_at`)
SELECT `id`, 'inventory.multi_warehouse', '0', NOW()
FROM `companies`;

-- =============================================================================
-- 2026-07-17: Purchase Inquiry module
-- Multi-vendor RFQ system. PO created ONLY on award (not at distribution time).
-- =============================================================================

CREATE TABLE `purchase_inquiries` (
  `id`                bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id`        bigint unsigned NOT NULL,
  `company_location_id` bigint unsigned NOT NULL,
  `inquiry_number`    varchar(50) NOT NULL,
  `title`             varchar(255) DEFAULT NULL,
  `required_by_date`  date DEFAULT NULL,
  `status`            enum('draft','sent','partially_responded','awarded','cancelled') NOT NULL DEFAULT 'draft',
  `notes`             text DEFAULT NULL,
  `internal_notes`    text DEFAULT NULL,
  `awarded_at`        datetime DEFAULT NULL,
  `created_by`        bigint unsigned NOT NULL,
  `created_at`        datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`        datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_company_inquiry` (`company_id`,`inquiry_number`),
  KEY `idx_company`  (`company_id`),
  KEY `idx_location` (`company_location_id`),
  KEY `idx_status`   (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `purchase_inquiry_items` (
  `id`             bigint unsigned NOT NULL AUTO_INCREMENT,
  `inquiry_id`     bigint unsigned NOT NULL,
  `product_id`     bigint unsigned NOT NULL,
  `product_name`   varchar(255) NOT NULL,
  `product_sku`    varchar(100) NOT NULL,
  `description`    text DEFAULT NULL,
  `required_qty`   decimal(15,4) NOT NULL,
  `product_uom_id` bigint unsigned NOT NULL,
  `uom_code`       varchar(20) NOT NULL,
  `sort_order`     int unsigned NOT NULL DEFAULT 0,
  `notes`          text DEFAULT NULL,
  `created_at`     datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`     datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_inquiry` (`inquiry_id`),
  KEY `idx_product` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Vendor participation record. No quote fields here -- quote lives on purchase_vendor_quotes.
CREATE TABLE `purchase_inquiry_vendors` (
  `id`                      bigint unsigned NOT NULL AUTO_INCREMENT,
  `inquiry_id`              bigint unsigned NOT NULL,
  `vendor_id`               bigint unsigned NOT NULL,
  `vendor_name`             varchar(255) NOT NULL,
  `vendor_contact_id`       bigint unsigned DEFAULT NULL,
  `vendor_contact_name`     varchar(255) DEFAULT NULL,
  `vendor_contact_email`    varchar(255) DEFAULT NULL,
  `vendor_address_snapshot` json DEFAULT NULL,
  `po_id`                   bigint unsigned DEFAULT NULL,
  `status`                  enum('pending','sent','responded','awarded','rejected') NOT NULL DEFAULT 'pending',
  `sent_at`                 datetime DEFAULT NULL,
  `responded_at`            datetime DEFAULT NULL,
  `internal_notes`          text DEFAULT NULL,
  `created_at`              datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`              datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_inquiry_vendor` (`inquiry_id`,`vendor_id`),
  KEY `idx_inquiry` (`inquiry_id`),
  KEY `idx_vendor`  (`vendor_id`),
  KEY `idx_po`      (`po_id`),
  KEY `idx_status`  (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Generic vendor quote document. inquiry_id nullable to support future standalone quotes.
CREATE TABLE `purchase_vendor_quotes` (
  `id`                     bigint unsigned NOT NULL AUTO_INCREMENT,
  `vendor_id`              bigint unsigned NOT NULL,
  `inquiry_id`             bigint unsigned DEFAULT NULL,
  `quote_status`           enum('draft','submitted','withdrawn','superseded','accepted','rejected') NOT NULL DEFAULT 'submitted',
  `vendor_quote_number`    varchar(100) DEFAULT NULL,
  `vendor_quote_date`      date DEFAULT NULL,
  `quote_validity_date`    date DEFAULT NULL,
  `payment_term_id`        bigint unsigned DEFAULT NULL,
  `payment_terms_snapshot` varchar(100) DEFAULT NULL,
  `delivery_terms`         varchar(255) DEFAULT NULL,
  `lead_time_days`         int unsigned DEFAULT NULL,
  `freight_charges`        decimal(15,4) NOT NULL DEFAULT 0.0000,
  `other_charges_label`    varchar(100) DEFAULT NULL,
  `other_charges`          decimal(15,4) NOT NULL DEFAULT 0.0000,
  `subtotal`               decimal(15,4) NOT NULL DEFAULT 0.0000,
  `tax_total`              decimal(15,4) NOT NULL DEFAULT 0.0000,
  `grand_total`            decimal(15,4) NOT NULL DEFAULT 0.0000,
  `vendor_quote_notes`     text DEFAULT NULL,
  `created_by`             bigint unsigned NOT NULL,
  `created_at`             datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`             datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_vendor_inquiry_quote` (`vendor_id`,`inquiry_id`),
  KEY `idx_vendor`  (`vendor_id`),
  KEY `idx_inquiry` (`inquiry_id`),
  KEY `idx_status`  (`quote_status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `purchase_vendor_quote_items` (
  `id`               bigint unsigned NOT NULL AUTO_INCREMENT,
  `inquiry_id`       bigint unsigned DEFAULT NULL,
  `quote_id`         bigint unsigned NOT NULL,
  `inquiry_item_id`  bigint unsigned DEFAULT NULL,
  `product_id`       bigint unsigned NOT NULL,
  `can_supply`       tinyint(1) NOT NULL DEFAULT 1,
  `unit_price`       decimal(15,4) NOT NULL DEFAULT 0.0000,
  `discount_amount`  decimal(15,4) NOT NULL DEFAULT 0.0000,
  `discount_info`    json DEFAULT NULL,
  `tax_amount`       decimal(15,4) NOT NULL DEFAULT 0.0000,
  `tax_info`         json DEFAULT NULL,
  `line_total`       decimal(15,4) NOT NULL DEFAULT 0.0000,
  `notes`            text DEFAULT NULL,
  `created_at`       datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`       datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_quote_item` (`quote_id`,`inquiry_item_id`),
  KEY `idx_inquiry`      (`inquiry_id`),
  KEY `idx_quote`        (`quote_id`),
  KEY `idx_inquiry_item` (`inquiry_item_id`),
  KEY `idx_product`      (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `purchase_inquiry_history` (
  `id`             bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id`     bigint unsigned NOT NULL,
  `inquiry_id`     bigint unsigned NOT NULL,
  `log_type`       enum(
                     'created',
                     'updated_details',
                     'item_added',
                     'item_updated',
                     'item_removed',
                     'vendor_added',
                     'vendor_removed',
                     'rfq_sent',
                     'vendor_responded',
                     'vendor_awarded',
                     'vendor_rejected',
                     'cancelled'
                   ) NOT NULL,
  `title`          varchar(255) NOT NULL,
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id`   bigint unsigned DEFAULT NULL,
  `meta`           json DEFAULT NULL,
  `created_by`     bigint unsigned NOT NULL,
  `created_at`     datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_company` (`company_id`),
  KEY `idx_inquiry` (`inquiry_id`),
  KEY `idx_event`   (`log_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Link PO back to originating inquiry (traceability)
ALTER TABLE `purchase_orders`
  ADD COLUMN `inquiry_id` bigint unsigned DEFAULT NULL AFTER `id`,
  ADD KEY `idx_po_inquiry` (`inquiry_id`);

-- Extend attachments entity enum to support inquiry documents
ALTER TABLE `attachments`
  MODIFY COLUMN `entity` enum(
    'activity',
    'crm_lead_history',
    'sales_order_history',
    'purchase_order_history',
    'purchase_inquiry',
    'purchase_inquiry_vendor',
    'purchase_inquiry_history'
  ) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL;

-- RBAC: purchase_inquiries feature
INSERT INTO `features` (`module_id`, `key`, `name`, `description`, `route`, `route_type`, `is_active`, `access_level`, `sort_order`)
SELECT m.id, 'purchase_inquiries', 'Inquiries', 'Create and manage purchase inquiries sent to multiple vendors for price comparison', '/purchase/inquiries', 'both', 1, 'public', 1
FROM `modules` m WHERE m.`key` = 'purchasing';

INSERT INTO `permissions` (`feature_id`, `action`, `label`)
SELECT id, 'read',       'View'       FROM `features` WHERE `key` = 'purchase_inquiries' UNION ALL
SELECT id, 'write',      'Write'      FROM `features` WHERE `key` = 'purchase_inquiries' UNION ALL
SELECT id, 'cancel',     'Cancel'     FROM `features` WHERE `key` = 'purchase_inquiries' UNION ALL
SELECT id, 'send_email', 'Email'      FROM `features` WHERE `key` = 'purchase_inquiries' UNION ALL
SELECT id, 'award',      'Award'      FROM `features` WHERE `key` = 'purchase_inquiries';

-- Link feature to purchasing module with display name 'Inquiries' (shorter, already in Purchasing section)
INSERT INTO `module_feature_map` (`module_id`, `feature_id`, `display_name`)
SELECT m.id, f.id, 'Inquiries'
FROM `modules` m, `features` f
WHERE m.`key` = 'purchasing' AND f.`key` = 'purchase_inquiries';

-- 2026-07-17: Rename location_id to company_location_id in purchase_inquiries for consistency with purchase_orders
ALTER TABLE `purchase_inquiries` RENAME COLUMN `location_id` TO `company_location_id`;

-- 2026-07-19: Remove rfq_sent status from purchase_orders (RFQ flow moved to Purchase Inquiries)
UPDATE `purchase_orders` SET `status` = 'draft' WHERE `status` = 'rfq_sent';
ALTER TABLE `purchase_orders`
  MODIFY COLUMN `status` enum('draft','confirmed','partially_received','received','cancelled') NOT NULL DEFAULT 'draft';

-- 2026-07-19: [C-5] Add missing log_type values to purchase_inquiry_history
ALTER TABLE `purchase_inquiry_history`
  MODIFY COLUMN `log_type` enum(
    'created','updated_details','updated_line_items',
    'item_added','item_updated','item_removed',
    'vendor_added','vendor_removed','rfq_sent','vendor_responded',
    'vendor_quote_withdrawn','vendor_awarded','vendor_rejected','cancelled'
  ) NOT NULL;

-- 2026-07-19: [M-1] Add fully_responded status to purchase_inquiries
ALTER TABLE `purchase_inquiries`
  MODIFY COLUMN `status` enum(
    'draft','sent','partially_responded','fully_responded','awarded','cancelled'
  ) NOT NULL DEFAULT 'draft';

-- 2026-07-19: Fix purchase_inquiries feature record â€” missing module_id, access_level, is_active, route, sort_order
-- Original INSERT omitted these columns so the feature was invisible in the role permissions UI.
-- sort_order = 1 places it first in the Purchasing section.
-- display_name = 'Inquiries' on module_feature_map (shorter label, already under Purchasing).
-- send_rfq permission replaced with send_email to reuse the shared Email column header.
UPDATE `features`
SET
  `module_id`    = (SELECT id FROM `modules` WHERE `key` = 'purchasing' LIMIT 1),
  `route`        = '/purchase/inquiries',
  `route_type`   = 'both',
  `is_active`    = 1,
  `access_level` = 'public',
  `sort_order`   = 0
WHERE `key` = 'purchase_inquiries';

UPDATE `module_feature_map` mfm
JOIN `features` f ON f.id = mfm.feature_id AND f.`key` = 'purchase_inquiries'
JOIN `modules` m ON m.id = mfm.module_id AND m.`key` = 'purchasing'
SET mfm.`display_name` = 'Inquiries';

-- Replace send_rfq with send_email on purchase_inquiries permissions
DELETE p FROM `permissions` p
JOIN `features` f ON f.id = p.feature_id AND f.`key` = 'purchase_inquiries'
WHERE p.`action` = 'send_rfq';

INSERT IGNORE INTO `permissions` (`feature_id`, `action`, `label`)
SELECT f.id, 'send_email', 'Email' FROM `features` f WHERE f.`key` = 'purchase_inquiries';

-- 2026-07-19: Enable data scope (All/Team/Own) for purchase_orders and purchase_inquiries
UPDATE `features`
SET `is_scopeable` = 1
WHERE `key` IN ('purchase_orders', 'purchase_inquiries');

-- =====================================================================
-- 2026-08-07: Terms & Conditions on Quotation / Sales Order
-- Two snapshot columns on sales_orders (sanitized HTML from Jodit editor):
--   quotation_terms â€” prefilled from company default at quotation creation,
--                     editable while quotation is open, frozen at conversion.
--   so_terms        â€” prefilled from company default at direct-SO creation
--                     or at quotation conversion, editable per order.
-- Company defaults live in company_settings (no schema change needed):
--   setting_key = 'doc_terms.quotation'   (HTML)
--   setting_key = 'doc_terms.sales_order' (HTML)
-- =====================================================================
ALTER TABLE `sales_orders`
  ADD COLUMN `quotation_terms` text DEFAULT NULL AFTER `internal_notes`,
  ADD COLUMN `so_terms`        text DEFAULT NULL AFTER `quotation_terms`;

-- =====================================================================
-- 2026-08-07: Consolidate rfq â†’ purchase_inquiry in company_email_doc_config
-- The email settings page previously saved vendor-RFQ email config under
-- document_type = 'rfq'. The PI service now reads 'purchase_inquiry'
-- consistently. Migrate any existing rfq rows before deploying.
-- =====================================================================

-- Step 1: Companies with both rows â€” copy rfq values into purchase_inquiry
UPDATE company_email_doc_config dest
JOIN company_email_doc_config src ON src.company_id = dest.company_id AND src.document_type = 'rfq'
SET
    dest.from_mode     = src.from_mode,
    dest.from_name     = src.from_name,
    dest.from_email    = src.from_email,
    dest.email_subject = src.email_subject,
    dest.email_body    = src.email_body,
    dest.email_cc      = src.email_cc,
    dest.email_bcc     = src.email_bcc,
    dest.updated_by    = src.updated_by
WHERE dest.document_type = 'purchase_inquiry';

-- Step 2: Companies with rfq row but no purchase_inquiry row â€” insert one
INSERT INTO company_email_doc_config
    (company_id, document_type, from_mode, from_name, from_email, email_subject, email_body, email_cc, email_bcc, updated_by)
SELECT
    company_id, 'purchase_inquiry', from_mode, from_name, from_email, email_subject, email_body, email_cc, email_bcc, updated_by
FROM company_email_doc_config
WHERE document_type = 'rfq'
  AND company_id NOT IN (SELECT company_id FROM company_email_doc_config WHERE document_type = 'purchase_inquiry');

-- Step 3: Remove orphaned rfq rows
DELETE FROM company_email_doc_config WHERE document_type = 'rfq';

-- =====================================================================
-- 2026-08-09: Proforma Invoice feature
-- Settings-gated (proforma_invoice = 0 by default), child of SO,
-- own sequence key, RBAC feature under sales module.
-- =====================================================================

CREATE TABLE `sales_proforma_invoices` (
  `id`                              bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id`                      bigint unsigned NOT NULL,
  `proforma_number`                 varchar(50) NOT NULL,
  `sales_order_id`                  bigint unsigned NOT NULL,
  `customer_id`                     bigint unsigned NOT NULL,
  `proforma_date`                   date NOT NULL,
  `valid_until`                     date DEFAULT NULL,
  `billing_address_snapshot`        text COMMENT 'JSON snapshot of billing address',
  `shipping_address_snapshot`       text COMMENT 'JSON snapshot of shipping address',
  `payment_terms`                   varchar(100) DEFAULT NULL,
  `notes`                           text DEFAULT NULL,
  `terms_conditions`                text DEFAULT NULL,
  `subtotal`                        decimal(15,4) NOT NULL DEFAULT '0.0000',
  `item_discount_total`             decimal(15,4) NOT NULL DEFAULT '0.0000',
  `subtotal_after_item_discount`    decimal(15,4) NOT NULL DEFAULT '0.0000',
  `order_discount_amount`           decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_total`                  decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_info`                   json DEFAULT NULL,
  `tax_amount`                      decimal(15,4) NOT NULL DEFAULT '0.0000',
  `round_off_amount`                decimal(10,4) NOT NULL DEFAULT '0.0000',
  `adjustment_label`                varchar(255) DEFAULT NULL,
  `adjustment_amount`               decimal(15,4) NOT NULL DEFAULT '0.0000',
  `grand_total`                     decimal(15,4) NOT NULL DEFAULT '0.0000',
  `status`                          enum('draft','sent','cancelled') NOT NULL DEFAULT 'draft',
  `is_outdated`                     tinyint(1) NOT NULL DEFAULT '0',
  `outdated_at`                     datetime DEFAULT NULL,
  `sent_at`                         datetime DEFAULT NULL,
  `created_by`                      bigint unsigned NOT NULL,
  `created_at`                      datetime DEFAULT NULL,
  `updated_at`                      datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_proforma_number` (`company_id`,`proforma_number`),
  KEY `idx_spfi_company` (`company_id`),
  KEY `idx_spfi_sales_order` (`sales_order_id`),
  KEY `idx_spfi_customer` (`customer_id`),
  KEY `idx_spfi_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `sales_proforma_invoice_items` (
  `id`                        bigint unsigned NOT NULL AUTO_INCREMENT,
  `sales_proforma_invoice_id` bigint unsigned NOT NULL,
  `sales_order_item_id`       bigint unsigned DEFAULT NULL,
  `product_id`                bigint unsigned NOT NULL,
  `product_name`              varchar(255) DEFAULT NULL COMMENT 'Snapshot',
  `sku`                       varchar(100) DEFAULT NULL COMMENT 'Snapshot',
  `description`               text DEFAULT NULL,
  `quantity`                  decimal(15,4) NOT NULL DEFAULT '0.0000',
  `product_uom_id`            bigint unsigned DEFAULT NULL,
  `uom_code`                  varchar(20) DEFAULT NULL,
  `unit_price`                decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_amount`           decimal(15,4) NOT NULL DEFAULT '0.0000',
  `discount_info`             json DEFAULT NULL,
  `taxable_amount`            decimal(15,4) NOT NULL DEFAULT '0.0000',
  `tax_amount`                decimal(15,4) NOT NULL DEFAULT '0.0000',
  `tax_info`                  json DEFAULT NULL,
  `line_total`                decimal(15,4) NOT NULL DEFAULT '0.0000',
  `sort_order`                int NOT NULL DEFAULT '0',
  `created_at`                datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_spfii_proforma` (`sales_proforma_invoice_id`),
  KEY `idx_spfii_so_item` (`sales_order_item_id`),
  KEY `idx_spfii_product` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `sales_proforma_invoice_history` (
  `id`                        bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id`                bigint unsigned NOT NULL,
  `sales_proforma_invoice_id` bigint unsigned NOT NULL,
  `log_type`                  enum('created','sent','cancelled','outdated') NOT NULL,
  `title`                     varchar(255) NOT NULL,
  `reference_type`            varchar(50) DEFAULT NULL,
  `reference_id`              bigint unsigned DEFAULT NULL,
  `meta`                      json DEFAULT NULL,
  `created_by`                bigint unsigned NOT NULL,
  `created_at`                datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_spfih_proforma` (`sales_proforma_invoice_id`),
  KEY `idx_spfih_company` (`company_id`),
  KEY `idx_event` (`log_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- RBAC: proforma_invoices feature under sales module
INSERT INTO `features` (`module_id`, `key`, `name`, `description`, `route`, `route_type`, `is_active`, `access_level`, `sort_order`)
SELECT m.id, 'proforma_invoices', 'Proforma Invoices', 'Create and manage proforma invoices for sales orders', '/sales/proforma-invoices', 'both', 1, 'public', 90
FROM `modules` m WHERE m.`key` = 'sales';

INSERT INTO `permissions` (`feature_id`, `action`, `label`)
SELECT id, 'read',       'View'   FROM `features` WHERE `key` = 'proforma_invoices' UNION ALL
SELECT id, 'create',     'Create' FROM `features` WHERE `key` = 'proforma_invoices' UNION ALL
SELECT id, 'cancel',     'Cancel' FROM `features` WHERE `key` = 'proforma_invoices' UNION ALL
SELECT id, 'send_email', 'Email'  FROM `features` WHERE `key` = 'proforma_invoices';

INSERT INTO `module_feature_map` (`module_id`, `feature_id`, `display_name`)
SELECT m.id, f.id, 'Proforma Invoices'
FROM `modules` m, `features` f
WHERE m.`key` = 'sales' AND f.`key` = 'proforma_invoices';

-- Declaration snapshots: stored at first issuance, never overwritten (snapshot-once pattern)
-- sales_orders: two-phase (quotation send → quotation_declaration; SO confirm → so_declaration)
ALTER TABLE `sales_orders`
    ADD COLUMN `quotation_declaration` TEXT NULL AFTER `quotation_terms`,
    ADD COLUMN `so_declaration` TEXT NULL AFTER `so_terms`;

-- sales_proforma_invoices: rename terms_conditions → invoice_terms; add invoice_declaration
ALTER TABLE `sales_proforma_invoices`
    CHANGE COLUMN `terms_conditions` `invoice_terms` TEXT NULL,
    ADD COLUMN `invoice_declaration` TEXT NULL AFTER `invoice_terms`;

-- purchase_orders and purchase_inquiries: declaration snapshot (T&C storage to be revisited separately)
ALTER TABLE `purchase_orders`
    ADD COLUMN `declaration_snapshot` TEXT NULL AFTER `adjustment_amount`;

ALTER TABLE `purchase_inquiries`
    ADD COLUMN `declaration_snapshot` TEXT NULL AFTER `internal_notes`;


-- Add sales_proforma_invoice_history to attachments entity enum
ALTER TABLE `attachments`
    MODIFY COLUMN `entity` ENUM('activity','crm_lead_history','sales_order_history','purchase_order_history','purchase_inquiry','purchase_inquiry_vendor','purchase_inquiry_history','sales_proforma_invoice_history') NOT NULL;


-- ─────────────────────────────────────────────────────────────────────────────
-- GST BIFURCATION — Phase 1 (2026-08-23)
-- ─────────────────────────────────────────────────────────────────────────────

-- 1. Tax component classification
ALTER TABLE `taxes`
  ADD COLUMN `gst_component` enum('none','gst','cess') NOT NULL DEFAULT 'none'
  AFTER `tax_treatment`;

-- 2. Backfill existing standard Indian GST taxes
UPDATE `taxes`
SET `gst_component` = 'gst'
WHERE `code` IN ('GST5', 'GST12', 'GST18', 'GST28')
  AND `tax_type` = 'percentage';
-- GST0 / TDS / Exempt intentionally stay 'none'

-- 3. Customer GST treatment (SEZ/export schema prep — logic deferred)
ALTER TABLE `customers`
  ADD COLUMN `gst_treatment` enum('b2b','b2c','sez','export','deemed_export','unregistered')
  NOT NULL DEFAULT 'b2b' AFTER `gstin`;

UPDATE `customers`
SET `gst_treatment` = IF(gstin IS NOT NULL AND gstin != '', 'b2b', 'b2c');

-- 4. Proforma Invoice — GST document fields
ALTER TABLE `sales_proforma_invoices`
  ADD COLUMN `place_of_supply_code`     varchar(5) DEFAULT NULL                                                               AFTER `payment_terms`,
  ADD COLUMN `place_of_supply_name`     varchar(100) DEFAULT NULL                                                             AFTER `place_of_supply_code`,
  ADD COLUMN `supply_type`              enum('intra_state','inter_state','ut_supply','sez_supply','export_supply') DEFAULT NULL AFTER `place_of_supply_name`,
  ADD COLUMN `customer_gstin_snapshot`  varchar(20) DEFAULT NULL                                                              AFTER `supply_type`,
  ADD COLUMN `reverse_charge`           tinyint(1) NOT NULL DEFAULT 0                                                        AFTER `customer_gstin_snapshot`,
  ADD COLUMN `cgst_total`               decimal(15,4) NOT NULL DEFAULT '0.0000'                                               AFTER `tax_amount`,
  ADD COLUMN `sgst_total`               decimal(15,4) NOT NULL DEFAULT '0.0000'                                               AFTER `cgst_total`,
  ADD COLUMN `ugst_total`               decimal(15,4) NOT NULL DEFAULT '0.0000'                                               AFTER `sgst_total`,
  ADD COLUMN `igst_total`               decimal(15,4) NOT NULL DEFAULT '0.0000'                                               AFTER `ugst_total`,
  ADD COLUMN `cess_total`               decimal(15,4) NOT NULL DEFAULT '0.0000'                                               AFTER `igst_total`,
  ADD COLUMN `gst_summary`              json DEFAULT NULL                                                                     AFTER `cess_total`;

-- 5. Sales Order — reverse_charge (Phase 2 schema prep; no logic change in Phase 1)
ALTER TABLE `sales_orders`
  ADD COLUMN `reverse_charge` tinyint(1) NOT NULL DEFAULT 0 AFTER `payment_terms`;

-- ─────────────────────────────────────────────────────────────────────────────
-- GST BIFURCATION — Phase 2 (2026-08-23)
-- ─────────────────────────────────────────────────────────────────────────────

-- (Phase 3 SQL appended below)

-- Sales Order — full GST document fields (reverse_charge already added in Phase 1)
ALTER TABLE `sales_orders`
  ADD COLUMN `place_of_supply_code`    varchar(5) DEFAULT NULL                                                                AFTER `reverse_charge`,
  ADD COLUMN `place_of_supply_name`    varchar(100) DEFAULT NULL                                                              AFTER `place_of_supply_code`,
  ADD COLUMN `supply_type`             enum('intra_state','inter_state','ut_supply','sez_supply','export_supply') DEFAULT NULL AFTER `place_of_supply_name`,
  ADD COLUMN `customer_gstin_snapshot` varchar(20) DEFAULT NULL                                                               AFTER `supply_type`,
  ADD COLUMN `cgst_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                AFTER `tax_amount`,
  ADD COLUMN `sgst_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                AFTER `cgst_total`,
  ADD COLUMN `ugst_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                AFTER `sgst_total`,
  ADD COLUMN `igst_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                AFTER `ugst_total`,
  ADD COLUMN `cess_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                AFTER `igst_total`,
  ADD COLUMN `gst_summary`             json DEFAULT NULL                                                                      AFTER `cess_total`;

-- ─────────────────────────────────────────────────────────────────────────────
-- GST BIFURCATION — Phase 3 (2026-08-23)
-- ─────────────────────────────────────────────────────────────────────────────

-- Purchase Order — full GST document fields
ALTER TABLE `purchase_orders`
  ADD COLUMN `reverse_charge`          tinyint(1) NOT NULL DEFAULT 0                                                            AFTER `payment_terms`,
  ADD COLUMN `place_of_supply_code`    varchar(5) DEFAULT NULL                                                                  AFTER `reverse_charge`,
  ADD COLUMN `place_of_supply_name`    varchar(100) DEFAULT NULL                                                                AFTER `place_of_supply_code`,
  ADD COLUMN `supply_type`             enum('intra_state','inter_state','ut_supply','sez_supply','export_supply') DEFAULT NULL   AFTER `place_of_supply_name`,
  ADD COLUMN `vendor_gstin_snapshot`   varchar(20) DEFAULT NULL                                                                  AFTER `supply_type`,
  ADD COLUMN `cgst_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                   AFTER `tax_amount`,
  ADD COLUMN `sgst_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                   AFTER `cgst_total`,
  ADD COLUMN `ugst_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                   AFTER `sgst_total`,
  ADD COLUMN `igst_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                   AFTER `ugst_total`,
  ADD COLUMN `cess_total`              decimal(15,4) NOT NULL DEFAULT '0.0000'                                                   AFTER `igst_total`,
  ADD COLUMN `gst_summary`             json DEFAULT NULL                                                                         AFTER `cess_total`;

-- Purchase Inquiry — PoS only (no pricing/totals on inquiry documents)
ALTER TABLE `purchase_inquiries`
  ADD COLUMN `place_of_supply_code`    varchar(5) DEFAULT NULL                                                                  AFTER `required_by_date`,
  ADD COLUMN `place_of_supply_name`    varchar(100) DEFAULT NULL                                                                AFTER `place_of_supply_code`;

-- ─────────────────────────────────────────────────────────────────────────────
-- GST BIFURCATION — Phase 2+3 Revision (2026-08-24)
-- Industry standard review: computed GST amounts belong on Tax Invoice / Purchase Bill,
-- not on SO or PO. reverse_charge and supply_type not standard on commercial documents.
-- Place of Supply stays on SO and PO (SAP/Odoo/Zoho standard). PoS removed from PI (not standard on RFQ).
-- ─────────────────────────────────────────────────────────────────────────────

ALTER TABLE `sales_orders`
  DROP COLUMN `reverse_charge`,
  DROP COLUMN `supply_type`,
  DROP COLUMN `cgst_total`,
  DROP COLUMN `sgst_total`,
  DROP COLUMN `ugst_total`,
  DROP COLUMN `igst_total`,
  DROP COLUMN `cess_total`,
  DROP COLUMN `gst_summary`;

ALTER TABLE `purchase_orders`
  DROP COLUMN `reverse_charge`,
  DROP COLUMN `supply_type`,
  DROP COLUMN `cgst_total`,
  DROP COLUMN `sgst_total`,
  DROP COLUMN `ugst_total`,
  DROP COLUMN `igst_total`,
  DROP COLUMN `cess_total`,
  DROP COLUMN `gst_summary`;

ALTER TABLE `purchase_inquiries`
  DROP COLUMN `place_of_supply_code`,
  DROP COLUMN `place_of_supply_name`;

-- ─────────────────────────────────────────────────────────────────────────────
-- BILLING ADDRESS + GSTIN — Phase 1 (2026-08-24)
-- Add GSTIN to customer_addresses for billing addresses (multi-state registrations)
-- ─────────────────────────────────────────────────────────────────────────────

ALTER TABLE `customer_addresses`
  ADD COLUMN `gstin` varchar(15) DEFAULT NULL AFTER `country`;

-- 2026-10-03: purchase_orders — add terms_conditions column for per-PO T&C storage
ALTER TABLE `purchase_orders`
    ADD COLUMN `terms_conditions` TEXT NULL AFTER `adjustment_amount`;

-- 2026-10-05: Consolidate vendor snapshot fields on purchase_orders.
-- Replaces vendor_address_snapshot (JSON) + vendor_gstin_snapshot (varchar)
-- with a single vendor_snapshot JSON column (name, gstin, pan, phone, address).

ALTER TABLE `purchase_orders`
  ADD COLUMN `vendor_snapshot` JSON DEFAULT NULL AFTER `declaration_snapshot`;

-- Backfill all existing rows. vendor_gstin_snapshot preferred over live gstin
-- (it was the value recorded at order time).
UPDATE `purchase_orders` po
LEFT JOIN `vendors` v ON v.id = po.vendor_id
SET po.`vendor_snapshot` = JSON_OBJECT(
  'name',    COALESCE(v.display_name, ''),
  'gstin',   COALESCE(po.vendor_gstin_snapshot, v.gstin, ''),
  'pan',     COALESCE(v.pan, ''),
  'phone',   COALESCE(v.phone, ''),
  'address', IF(po.vendor_address_snapshot IS NOT NULL,
               po.vendor_address_snapshot,
               JSON_OBJECT())
);

-- Drop old columns AFTER code is deployed and backfill verified.
ALTER TABLE `purchase_orders`
  DROP COLUMN `vendor_address_snapshot`,
  DROP COLUMN `vendor_gstin_snapshot`;

-- Customer PO Number and PO Date on sales orders (SO only — not used for quotations)
ALTER TABLE `sales_orders`
  ADD COLUMN `po_number` VARCHAR(100) NULL DEFAULT NULL AFTER `reference`,
  ADD COLUMN `po_date`   DATE         NULL DEFAULT NULL AFTER `po_number`;

-- ─────────────────────────────────────────────────────────────────────────────
-- EXTRA CHARGES — Phase 1: master table (2026-11-07)
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE extra_charges (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_id          INT UNSIGNED NOT NULL,
    name                VARCHAR(150) NOT NULL,
    applies_to          ENUM('sales','purchase','both') NOT NULL DEFAULT 'both',
    default_tax_id      INT UNSIGNED NULL,
    sac_code            VARCHAR(20) NULL,
    refund_policy       ENUM('never','pro_rata','full_only','manual') NOT NULL DEFAULT 'manual',
    affects_landed_cost TINYINT(1) NOT NULL DEFAULT 0,
    is_active           TINYINT(1) NOT NULL DEFAULT 1,
    sort_order          SMALLINT NOT NULL DEFAULT 0,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_company (company_id),
    FOREIGN KEY (company_id) REFERENCES companies(id),
    FOREIGN KEY (default_tax_id) REFERENCES taxes(id)
);

-- Seed extra_charges defaults for all existing companies (safe to re-run — skips companies already seeded)
INSERT INTO extra_charges
    (company_id, name, applies_to, refund_policy, affects_landed_cost, sort_order, created_at, updated_at)
SELECT
    c.id,
    s.name,
    s.applies_to,
    s.refund_policy,
    s.affects_landed_cost,
    s.sort_order,
    NOW(),
    NOW()
FROM companies c
JOIN (
    SELECT 'Freight / Shipping'   AS name, 'both'     AS applies_to, 'never'    AS refund_policy, 1 AS affects_landed_cost, 10 AS sort_order UNION ALL
    SELECT 'Packaging',                    'both',                   'never',                   0,                        20 UNION ALL
    SELECT 'Insurance',                    'both',                   'pro_rata',                1,                        30 UNION ALL
    SELECT 'Loading / Unloading',          'both',                   'never',                   1,                        40 UNION ALL
    SELECT 'Installation',                 'sales',                  'never',                   0,                        50 UNION ALL
    SELECT 'Inspection / Testing',         'purchase',               'never',                   1,                        60 UNION ALL
    SELECT 'Custom / Import Duty',         'purchase',               'never',                   1,                        70 UNION ALL
    SELECT 'Miscellaneous',                'both',                   'manual',                  0,                        80
) s
WHERE c.id NOT IN (
    SELECT DISTINCT company_id FROM extra_charges
);

-- ============================================================
-- Extra Charges on Sales Orders (Phase 4, 2026-11-07)
-- ============================================================

CREATE TABLE `sales_order_extra_charges` (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    company_id              INT UNSIGNED NOT NULL,
    sales_order_id          BIGINT UNSIGNED NOT NULL,
    extra_charge_id         INT UNSIGNED DEFAULT NULL,
    label                   VARCHAR(150) NOT NULL,
    amount                  DECIMAL(15,4) NOT NULL DEFAULT 0,
    taxable_amount          DECIMAL(15,4) NOT NULL DEFAULT 0,
    tax_amount              DECIMAL(15,4) NOT NULL DEFAULT 0,
    tax_info                JSON DEFAULT NULL,
    tax_classification_code VARCHAR(20) DEFAULT NULL,
    tax_classification_type VARCHAR(10) DEFAULT NULL,
    sort_order              SMALLINT NOT NULL DEFAULT 0,
    created_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_soec_order (sales_order_id),
    INDEX idx_soec_company (company_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `sales_orders`
  ADD COLUMN `charges_subtotal`  DECIMAL(15,4) NOT NULL DEFAULT '0.0000' AFTER `grand_total`,
  ADD COLUMN `charges_tax_total` DECIMAL(15,4) NOT NULL DEFAULT '0.0000' AFTER `charges_subtotal`;

-- Phase 5: Purchase Order Extra Charges
CREATE TABLE `purchase_order_extra_charges` (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    company_id              INT UNSIGNED NOT NULL,
    purchase_order_id       BIGINT UNSIGNED NOT NULL,
    extra_charge_id         INT UNSIGNED DEFAULT NULL,
    label                   VARCHAR(150) NOT NULL,
    amount                  DECIMAL(15,4) NOT NULL DEFAULT 0,
    taxable_amount          DECIMAL(15,4) NOT NULL DEFAULT 0,
    tax_amount              DECIMAL(15,4) NOT NULL DEFAULT 0,
    tax_info                JSON DEFAULT NULL,
    tax_classification_code VARCHAR(20) DEFAULT NULL,
    tax_classification_type VARCHAR(10) DEFAULT NULL,
    sort_order              SMALLINT NOT NULL DEFAULT 0,
    created_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_poec_order (purchase_order_id),
    INDEX idx_poec_company (company_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `purchase_orders`
  ADD COLUMN `charges_subtotal`  DECIMAL(15,4) NOT NULL DEFAULT '0.0000' AFTER `grand_total`,
  ADD COLUMN `charges_tax_total` DECIMAL(15,4) NOT NULL DEFAULT '0.0000' AFTER `charges_subtotal`;

-- Phase 6: Proforma Invoice Extra Charges (2026-11-08)
CREATE TABLE `sales_proforma_invoice_extra_charges` (
    id                           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    company_id                   INT UNSIGNED NOT NULL,
    sales_proforma_invoice_id    BIGINT UNSIGNED NOT NULL,
    extra_charge_id              INT UNSIGNED DEFAULT NULL,
    label                        VARCHAR(150) NOT NULL,
    amount                       DECIMAL(15,4) NOT NULL DEFAULT 0,
    taxable_amount               DECIMAL(15,4) NOT NULL DEFAULT 0,
    tax_amount                   DECIMAL(15,4) NOT NULL DEFAULT 0,
    tax_info                     JSON DEFAULT NULL,
    tax_classification_code      VARCHAR(20) DEFAULT NULL,
    tax_classification_type      VARCHAR(10) DEFAULT NULL,
    sort_order                   SMALLINT NOT NULL DEFAULT 0,
    created_at                   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at                   TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_spiec_pi (sales_proforma_invoice_id),
    INDEX idx_spiec_company (company_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE `sales_proforma_invoices`
  ADD COLUMN `charges_subtotal`  DECIMAL(15,4) NOT NULL DEFAULT '0.0000' AFTER `grand_total`,
  ADD COLUMN `charges_tax_total` DECIMAL(15,4) NOT NULL DEFAULT '0.0000' AFTER `charges_subtotal`;

-- Phase 2: Document Locking (2026-11-08)
-- Auto-locked on confirmation when company setting is enabled.
-- Requires 'unlock' permission (separate from 'write') to unlock.
ALTER TABLE `sales_orders`
  ADD COLUMN `is_locked` TINYINT(1) NOT NULL DEFAULT 0 AFTER so_declaration;

ALTER TABLE `purchase_orders`
  ADD COLUMN `is_locked` TINYINT(1) NOT NULL DEFAULT 0 AFTER vendor_snapshot;

-- Add 'unlock' action to sales_orders and purchase_orders features.
-- Without these rows the action never appears in the role permissions UI,
-- and canDo('sales_orders'/'purchase_orders', 'unlock') always returns false for non-owners.
INSERT IGNORE INTO `permissions` (`feature_id`, `action`, `label`)
SELECT f.id, 'unlock', 'Unlock'
FROM `features` f
WHERE f.`key` IN ('sales_orders', 'purchase_orders');

-- Add missing log_type values to sales_order_history
-- locked/unlocked from Order.php lock/unlock methods
-- quotation_* from Order.php quotation status transitions
-- proforma_* from ProformaInvoice.php SO-side history entries
ALTER TABLE `sales_order_history`
  MODIFY COLUMN `log_type` enum(
    'created','updated_details','updated_line_items','status_changed',
    'dn_created','dn_updated','dn_status_changed','email_sent',
    'return_created','return_updated','return_status_changed',
    'locked','unlocked',
    'quotation_created','quotation_confirmed','quotation_cancelled',
    'proforma_created','proforma_cancelled','proforma_outdated','proforma_updated'
  ) NOT NULL;

-- Add 'updated' to sales_proforma_invoice_history log_type (for PI edit feature)
ALTER TABLE `sales_proforma_invoice_history`
  MODIFY COLUMN `log_type` enum('created','sent','cancelled','outdated','updated') NOT NULL;

-- Normalize proforma_invoices permissions to match SO/PO pattern:
-- 'write' covers both create and edit; existing 'create' grants are backfilled to 'write'
INSERT IGNORE INTO `permissions` (`feature_id`, `action`, `label`)
SELECT id, 'write', 'Create / Edit' FROM `features` WHERE `key` = 'proforma_invoices';

INSERT IGNORE INTO `role_permissions` (`role_id`, `permission_id`, `data_scope`)
SELECT rp.role_id, pWrite.id, rp.data_scope
FROM `role_permissions` rp
JOIN `permissions` pOld   ON pOld.id  = rp.permission_id
JOIN `features`   f       ON f.id     = pOld.feature_id
JOIN `permissions` pWrite ON pWrite.feature_id = f.id AND pWrite.action = 'write'
WHERE f.`key` = 'proforma_invoices' AND pOld.action = 'create';
