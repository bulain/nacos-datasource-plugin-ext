/*
 * Copyright 1999-2024 Bulain.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = config_info   */
/******************************************/
create table config_info (
  id bigint not null generated always as identity,
  data_id varchar(255) not null,
  group_id varchar(128),
  content text not null,
  md5 varchar(32),
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  src_user text,
  src_ip varchar(50),
  app_name varchar(128),
  tenant_id varchar(128) default '',
  c_desc varchar(256),
  c_use varchar(64),
  effect varchar(64),
  type varchar(64),
  c_schema text,
  encrypted_data_key varchar(1024) default '',
  primary key (id)
) ;
create unique index uk_configinfo_1 on config_info (data_id,group_id,tenant_id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = config_info_gray   */
/******************************************/
CREATE TABLE config_info_gray (
  id                 bigint       NOT NULL generated always as identity,
  data_id            varchar(255) NOT NULL,
  group_id           varchar(128) NOT NULL,
  content            text         NOT NULL,
  md5                varchar(32)           default NULL,
  src_user           text,
  src_ip             varchar(100),
  gmt_create         timestamp(3) not null default localtimestamp,
  gmt_modified       timestamp(3) not null default localtimestamp,
  app_name           varchar(128),
  tenant_id          varchar(128)          default '',
  gray_name          varchar(128) NOT NULL,
  gray_rule          text         NOT NULL,
  encrypted_data_key varchar(256)          default '',
  PRIMARY KEY (id)
);
create unique index uk_configinfogray_1 on config_info_gray(data_id,group_id,tenant_id,gray_name);
create index idx_configinfogray_2 on config_info_gray(data_id,gmt_modified);
create index idx_configinfogray_3 on config_info_gray(gmt_modified);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = config_tags_relation   */
/******************************************/
create table config_tags_relation (
  id bigint not null,
  tag_name varchar(128) not null,
  tag_type varchar(64),
  data_id varchar(255) not null,
  group_id varchar(128) not null,
  tenant_id varchar(128) default '',
  nid bigint not null generated always as identity,
  primary key (nid)
);
create unique index uk_configtagrelation_1 on config_tags_relation (id,tag_name,tag_type);
create index idx_tenant_id on config_tags_relation (tenant_id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = group_capacity   */
/******************************************/
create table group_capacity (
  id bigint not null generated always as identity,
  group_id varchar(128) not null default '',
  quota integer not null default '0',
  usage integer not null default '0',
  max_size integer not null default '0',
  max_aggr_count integer not null default '0',
  max_aggr_size integer not null default '0',
  max_history_count integer not null default '0',
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  primary key (id)
);
create unique index uk_groupcapacity_1 on group_capacity (group_id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = his_config_info   */
/******************************************/
create table his_config_info (
  id bigint not null,
  nid bigint not null generated always as identity,
  data_id varchar(255) not null,
  group_id varchar(128) not null,
  app_name varchar(128),
  content text not null,
  md5 varchar(32),
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  src_user text,
  src_ip varchar(50),
  op_type char(10),
  tenant_id varchar(128) default '',
  encrypted_data_key varchar(1024) default '',
  publish_type varchar(50)  default 'formal',
  gray_name varchar(50)  default null,
  ext_info text default null,
  primary key (nid)
);
create index idx_hisconfiginfo_1 on his_config_info (gmt_create);
create index idx_hisconfiginfo_2 on his_config_info (gmt_modified);
create index idx_hisconfiginfo_3 on his_config_info (data_id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = tenant_capacity   */
/******************************************/
create table tenant_capacity (
  id bigint not null generated always as identity,
  tenant_id varchar(128) not null default '',
  quota integer not null default '0',
  usage integer not null default '0',
  max_size integer not null default '0',
  max_aggr_count integer not null default '0',
  max_aggr_size integer not null default '0',
  max_history_count integer not null default '0',
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  primary key (id)
);
create unique index uk_tenantcapacity_1 on tenant_capacity (tenant_id);

create table tenant_info (
  id bigint not null generated always as identity,
  kp varchar(128) not null,
  tenant_id varchar(128) default '',
  tenant_name varchar(128) default '',
  tenant_desc varchar(256),
  create_source varchar(32),
  gmt_create bigint not null,
  gmt_modified bigint not null,
  primary key (id)
);
create unique index uk_tenantinfo_1 on tenant_info (kp,tenant_id);
create index idx_tenantinfo_1 on tenant_info (tenant_id);

create table users (
	username varchar(50) not null,
	password varchar(500) not null,
	enabled smallint not null,
	primary key (username)
);

create table roles (
	username varchar(50) not null,
	role varchar(50) not null
);
create unique index uk_roles_1 on roles (username, role);

create table permissions (
    role varchar(50) not null,
    resource varchar(512) not null,
    action varchar(8) not null
);
create unique index uk_permissions_1 on permissions (role,resource,action);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = pipeline_execution   */
/******************************************/
create table pipeline_execution (
  execution_id  varchar(64)  not null,
  resource_type varchar(32)  not null,
  resource_name varchar(256) not null,
  namespace_id  varchar(128),
  version       varchar(64),
  status        varchar(32)  not null,
  pipeline      text         not null,
  create_time   bigint       not null,
  update_time   bigint       not null,
  primary key (execution_id)
);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource   */
/******************************************/
create table ai_resource (
  id bigint not null generated always as identity,
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  name varchar(256) not null,
  type varchar(32) not null,
  c_desc varchar(2048),
  status varchar(32),
  namespace_id varchar(128) not null default '',
  biz_tags varchar(1024),
  ext text,
  c_from varchar(256) not null default 'local',
  version_info text,
  meta_version bigint not null default 1,
  scope varchar(16) not null default 'PRIVATE',
  owner varchar(128) not null default '',
  download_count bigint not null default 0,
  primary key (id)
);
create unique index uk_airesource_1 on ai_resource (namespace_id,name,type,c_from);
create index idx_airesource_1 on ai_resource (name);
create index idx_airesource_2 on ai_resource (type);
create index idx_airesource_3 on ai_resource (gmt_modified);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_version   */
/******************************************/
create table ai_resource_version (
  id bigint not null generated always as identity,
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  type varchar(32) not null,
  author varchar(128),
  name varchar(256) not null,
  c_desc varchar(2048),
  status varchar(32) not null,
  version varchar(64) not null,
  namespace_id varchar(128) not null default '',
  storage text,
  publish_pipeline_info text,
  download_count bigint not null default 0,
  primary key (id)
);
create unique index uk_airesourceversion_1 on ai_resource_version (namespace_id,name,type,version);
create index idx_airesourceversion_1 on ai_resource_version (name);
create index idx_airesourceversion_2 on ai_resource_version (status);
create index idx_airesourceversion_3 on ai_resource_version (gmt_modified);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_search_document   */
/******************************************/
create table ai_resource_search_document (
  id bigint not null generated always as identity,
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  namespace_id varchar(128) not null default '',
  resource_type varchar(32) not null,
  resource_name varchar(256) not null,
  resource_version varchar(64) not null,
  display_name varchar(256) not null,
  c_desc varchar(2048),
  tags text,
  capabilities text,
  representative_queries text,
  metadata text,
  source_digest varchar(64) not null,
  status varchar(32) not null,
  generate_mode varchar(32) not null,
  primary key (id)
);
create unique index uk_search_document_resource_version on ai_resource_search_document (namespace_id,resource_type,resource_name,resource_version);
create index idx_search_document_type_status on ai_resource_search_document (namespace_id,resource_type,status,resource_name,id);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_search_chunk   */
/******************************************/
create table ai_resource_search_chunk (
  id bigint not null generated always as identity,
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  document_id bigint not null,
  namespace_id varchar(128) not null default '',
  resource_type varchar(32) not null,
  resource_name varchar(256) not null,
  resource_version varchar(64) not null,
  chunk_type varchar(64) not null,
  chunk_text text not null,
  canonical_text text not null,
  language varchar(16),
  chunk_hash varchar(64) not null,
  metadata text,
  status varchar(32) not null,
  primary key (id)
);
create index idx_search_chunk_document on ai_resource_search_chunk (document_id);
create index idx_search_chunk_hash on ai_resource_search_chunk (chunk_hash);
create index idx_search_chunk_resource on ai_resource_search_chunk (namespace_id,resource_type,resource_name,resource_version);
create index idx_search_chunk_type_status on ai_resource_search_chunk (namespace_id,resource_type,status);

/******************************************/
/*   数据库全名 = nacos_config   */
/*   表名称 = ai_resource_task   */
/******************************************/
create table ai_resource_task (
  task_key varchar(64) not null,
  namespace_id varchar(128) not null default '',
  task_type varchar(64) not null,
  task_stage varchar(32) not null,
  status varchar(16) not null,
  task_payload text not null,
  task_result text,
  retry_count integer not null default 0,
  revision bigint not null default 1,
  lease_token bigint not null default 0,
  next_execute_at bigint not null,
  lease_expire_at bigint,
  last_error varchar(2000),
  gmt_create timestamp not null default localtimestamp,
  gmt_modified timestamp not null default localtimestamp,
  primary key (task_key)
);
create index idx_ai_resource_task_due on ai_resource_task (task_type,status,next_execute_at);
create index idx_ai_resource_task_lease on ai_resource_task (task_type,status,lease_expire_at);
