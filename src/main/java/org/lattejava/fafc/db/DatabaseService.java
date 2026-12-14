/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.db;

import module java.base;
import module org.lattejava.database;
import module org.lattejava.fafc;

import java.sql.Connection;
import java.sql.SQLException;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import org.jooq.DSLContext;
import org.jooq.Records;
import org.jooq.SQLDialect;
import org.jooq.impl.DSL;
import org.lattejava.fafc.db.jooq.tables.records.DeploymentsRecord;
import org.lattejava.fafc.db.jooq.tables.records.MembersRecord;
import org.lattejava.fafc.db.jooq.tables.records.OrganizationsRecord;
import org.lattejava.fafc.model.Member;
import org.lattejava.web.Configuration;

import static org.lattejava.fafc.db.jooq.Tables.DEPLOYMENTS;
import static org.lattejava.fafc.db.jooq.Tables.MEMBERS;
import static org.lattejava.fafc.db.jooq.Tables.ORGANIZATIONS;

/**
 * PostgreSQL-backed data access, implemented with jOOQ over a HikariCP connection pool. This service owns the
 * persistence setup entirely. It builds the connection pool and the {@link DSLContext} from the {@code db.*} settings
 * and applies any pending SQL migrations (classpath {@code db/*.sql}) at construction time, so the rest of the
 * application never touches connections or the persistence technology directly.
 *
 * <p>Enum columns ({@code state}, {@code role}) and the epoch-millis BIGINT timestamp columns are mapped to the Java
 * enums and {@link Instant} by jOOQ forced-type converters generated into the {@code org.lattejava.fafc.db.jooq}
 * package, so the typed fields used below carry the domain types directly.
 */
public class DatabaseService {
  private static final System.Logger LOG = System.getLogger(DatabaseService.class.getName());
  private final HikariDataSource dataSource;
  private final DSLContext dsl;

  public DatabaseService(Configuration config) {
    HikariConfig hikariConfig = new HikariConfig();
    hikariConfig.setJdbcUrl(config.get("db.url"));
    hikariConfig.setUsername(config.get("db.username"));
    hikariConfig.setPassword(config.get("db.password"));
    hikariConfig.setPoolName("fusionauth-free-cloud");
    this.dataSource = new HikariDataSource(hikariConfig);

    // Apply any pending SQL migrations (classpath db/*.sql) before anything else touches the schema
    try (Connection connection = dataSource.getConnection()) {
      var applied = new Migrator(connection, "db").migrate();
      if (!applied.isEmpty()) {
        LOG.log(System.Logger.Level.INFO, "Applied database migrations " + applied);
      }
    } catch (MigrationException | SQLException e) {
      dataSource.close();
      throw new IllegalStateException("Unable to migrate the database", e);
    }

    this.dsl = DSL.using(dataSource, SQLDialect.POSTGRES);
  }

  private static Deployment toDeployment(DeploymentsRecord r) {
    return new Deployment(r.getOrganizationId(), r.getDurableId(), r.getState(), r.getCreatedAt());
  }

  private static Member toMember(MembersRecord r) {
    return new Member(
        r.getOrganizationId(),
        r.getUserId(),
        r.getRole(),
        r.getState(),
        r.getInvitedBy(),
        r.getInvitedAt(),
        r.getJoinedAt()
    );
  }

  private static Organization toOrganization(OrganizationsRecord r) {
    return new Organization(r.getId(), r.getCloudId(), r.getName(), r.getCreatedAt());
  }

  /**
   * Closes the underlying connection pool. Invoked from {@code Services.shutdown()}.
   */
  /**
   * Claims the work on a deployment for one app process, so that no other process does the same work at the same
   * time. The claim is given when nobody holds one, when the process holds it already, or when the claim of another
   * process has ended.
   *
   * @param organizationId The organization of the deployment.
   * @param owner          The name of the app process.
   * @param now            The current time, which ends any claim that expires before it.
   * @param expiresAt      When the new claim ends, unless it is renewed.
   * @return True if the process now holds the claim.
   */
  public boolean claimDeployment(UUID organizationId, String owner, Instant now, Instant expiresAt) {
    return dsl.update(DEPLOYMENTS)
              .set(DEPLOYMENTS.CLAIMED_BY, owner)
              .set(DEPLOYMENTS.CLAIM_EXPIRES_AT, expiresAt)
              .where(DEPLOYMENTS.ORGANIZATION_ID.eq(organizationId))
              .and(DEPLOYMENTS.CLAIMED_BY.isNull()
                                         .or(DEPLOYMENTS.CLAIMED_BY.eq(owner))
                                         .or(DEPLOYMENTS.CLAIM_EXPIRES_AT.lt(now)))
              .execute() == 1;
  }

  public void close() {
    dataSource.close();
  }

  public void deleteMember(UUID organizationId, UUID userId) {
    dsl.deleteFrom(MEMBERS)
       .where(MEMBERS.ORGANIZATION_ID.eq(organizationId))
       .and(MEMBERS.USER_ID.eq(userId))
       .execute();
  }

  /**
   * Deletes the organization. Its members and its deployment are deleted with it by the foreign key cascade.
   *
   * @param id The id of the organization.
   */
  public void deleteOrganization(UUID id) {
    dsl.deleteFrom(ORGANIZATIONS).where(ORGANIZATIONS.ID.eq(id)).execute();
  }

  public List<Member> findActiveOwners(UUID organizationId) {
    return dsl.selectFrom(MEMBERS)
              .where(MEMBERS.ORGANIZATION_ID.eq(organizationId))
              .and(MEMBERS.ROLE.eq(Role.OWNER))
              .and(MEMBERS.STATE.eq(MembershipState.ACTIVE))
              .fetch(DatabaseService::toMember);
  }

  public Optional<Deployment> findDeployment(UUID organizationId) {
    return dsl.selectFrom(DEPLOYMENTS)
              .where(DEPLOYMENTS.ORGANIZATION_ID.eq(organizationId))
              .fetchOptional(DatabaseService::toDeployment);
  }

  /**
   * @param organizationId The organization of the deployment.
   * @return The stored API key of the organization's instance, which is encrypted. Empty if the organization has no
   *     deployment, or the deployment has no key yet.
   */
  public Optional<String> findDeploymentAPIKey(UUID organizationId) {
    return dsl.select(DEPLOYMENTS.API_KEY)
              .from(DEPLOYMENTS)
              .where(DEPLOYMENTS.ORGANIZATION_ID.eq(organizationId))
              .and(DEPLOYMENTS.API_KEY.isNotNull())
              .fetchOptional(DEPLOYMENTS.API_KEY);
  }

  /**
   * @param organizationId The organization of the deployment.
   * @return The stored password of the instance's login to the email relay, which is encrypted. Empty if the
   *     organization has no deployment, or the deployment has no password yet.
   */
  public Optional<String> findDeploymentSMTPPassword(UUID organizationId) {
    return dsl.select(DEPLOYMENTS.SMTP_PASSWORD)
              .from(DEPLOYMENTS)
              .where(DEPLOYMENTS.ORGANIZATION_ID.eq(organizationId))
              .and(DEPLOYMENTS.SMTP_PASSWORD.isNotNull())
              .fetchOptional(DEPLOYMENTS.SMTP_PASSWORD);
  }

  public Optional<Member> findMember(UUID organizationId, UUID userId) {
    return dsl.selectFrom(MEMBERS)
              .where(MEMBERS.ORGANIZATION_ID.eq(organizationId))
              .and(MEMBERS.USER_ID.eq(userId))
              .fetchOptional(DatabaseService::toMember);
  }

  public Optional<Organization> findOrganization(UUID id) {
    return dsl.selectFrom(ORGANIZATIONS)
              .where(ORGANIZATIONS.ID.eq(id))
              .fetchOptional(DatabaseService::toOrganization);
  }

  public Optional<Organization> findOrganizationByCloudId(String cloudId) {
    return dsl.selectFrom(ORGANIZATIONS)
              .where(ORGANIZATIONS.CLOUD_ID.eq(cloudId))
              .fetchOptional(DatabaseService::toOrganization);
  }

  /**
   * Stores the API key of the organization's instance, unless the deployment already has one. The key in the instance
   * can never be replaced, so the first one stored is kept.
   *
   * @param organizationId The organization of the deployment.
   * @param apiKey         The encrypted API key.
   * @return True if the key was stored. False if the deployment already had a key, or does not exist.
   */
  public boolean initializeDeploymentAPIKey(UUID organizationId, String apiKey) {
    return dsl.update(DEPLOYMENTS)
              .set(DEPLOYMENTS.API_KEY, apiKey)
              .where(DEPLOYMENTS.ORGANIZATION_ID.eq(organizationId))
              .and(DEPLOYMENTS.API_KEY.isNull())
              .execute() == 1;
  }

  /**
   * Stores the password of the instance's login to the email relay, unless the deployment already has one. The
   * instance is only given the password once, so the first one stored is kept. The login works from this moment.
   *
   * @param organizationId The organization of the deployment.
   * @param password       The encrypted password.
   * @param hash           The hash of the password that the relay checks a login against.
   * @return True if the password was stored. False if the deployment already had one, or does not exist.
   */
  public boolean initializeDeploymentSMTPPassword(UUID organizationId, String password, String hash) {
    return dsl.update(DEPLOYMENTS)
              .set(DEPLOYMENTS.SMTP_PASSWORD, password)
              .set(DEPLOYMENTS.SMTP_PASSWORD_HASH, hash)
              .where(DEPLOYMENTS.ORGANIZATION_ID.eq(organizationId))
              .and(DEPLOYMENTS.SMTP_PASSWORD.isNull())
              .execute() == 1;
  }

  public void insertDeployment(Deployment deployment) {
    dsl.insertInto(DEPLOYMENTS)
       .set(DEPLOYMENTS.ORGANIZATION_ID, deployment.organizationId())
       .set(DEPLOYMENTS.DURABLE_ID, deployment.durableId())
       .set(DEPLOYMENTS.STATE, deployment.state())
       .set(DEPLOYMENTS.CREATED_AT, deployment.createdAt())
       .execute();
  }

  public void insertMember(Member member) {
    dsl.insertInto(MEMBERS)
       .set(MEMBERS.ORGANIZATION_ID, member.organizationId())
       .set(MEMBERS.USER_ID, member.userId())
       .set(MEMBERS.ROLE, member.role())
       .set(MEMBERS.STATE, member.state())
       .set(MEMBERS.INVITED_BY, member.invitedBy())
       .set(MEMBERS.INVITED_AT, member.invitedAt())
       .set(MEMBERS.JOINED_AT, member.joinedAt())
       .execute();
  }

  public void insertOrganization(Organization organization) {
    dsl.insertInto(ORGANIZATIONS)
       .set(ORGANIZATIONS.ID, organization.id())
       .set(ORGANIZATIONS.CLOUD_ID, organization.cloudId())
       .set(ORGANIZATIONS.NAME, organization.name())
       .set(ORGANIZATIONS.CREATED_AT, organization.createdAt())
       .execute();
  }

  /**
   * Lists the deployments that have not reached the last step.
   *
   * @return The deployments, oldest first.
   */
  public List<Deployment> listDeploymentsInProgress() {
    return dsl.selectFrom(DEPLOYMENTS)
              .where(DEPLOYMENTS.STATE.ne(DeploymentState.DONE))
              .orderBy(DEPLOYMENTS.CREATED_AT, DEPLOYMENTS.ORGANIZATION_ID)
              .fetch(DatabaseService::toDeployment);
  }

  /**
   * @param organizationIds The ids of organizations.
   * @return The members of those organizations, whatever the state of the membership.
   */
  public List<Member> listMembers(Collection<UUID> organizationIds) {
    return dsl.selectFrom(MEMBERS)
              .where(MEMBERS.ORGANIZATION_ID.in(organizationIds))
              .fetch(DatabaseService::toMember);
  }

  public List<Member> listMembers(UUID organizationId) {
    return dsl.selectFrom(MEMBERS)
              .where(MEMBERS.ORGANIZATION_ID.eq(organizationId))
              .fetch(DatabaseService::toMember);
  }

  /**
   * @param state A deployment state.
   * @return The deployments in that state, oldest first.
   */
  public List<Deployment> listDeployments(DeploymentState state) {
    return dsl.selectFrom(DEPLOYMENTS)
              .where(DEPLOYMENTS.STATE.eq(state))
              .orderBy(DEPLOYMENTS.CREATED_AT, DEPLOYMENTS.ORGANIZATION_ID)
              .fetch(DatabaseService::toDeployment);
  }

  /**
   * @param ids The ids of organizations.
   * @return The organizations with those ids that exist, ordered by cloud id.
   */
  public List<Organization> listOrganizations(Collection<UUID> ids) {
    return dsl.selectFrom(ORGANIZATIONS)
              .where(ORGANIZATIONS.ID.in(ids))
              .orderBy(ORGANIZATIONS.CLOUD_ID)
              .fetch(DatabaseService::toOrganization);
  }

  /**
   * Lists the organizations that the user is a member of, whatever the state of the membership.
   *
   * @param userId The user whose memberships drive the result.
   * @return The organizations, ordered by name and then cloud id.
   */
  public List<Organization> listOrganizationsForUser(UUID userId) {
    return dsl.select(ORGANIZATIONS.ID, ORGANIZATIONS.CLOUD_ID, ORGANIZATIONS.NAME, ORGANIZATIONS.CREATED_AT)
              .from(ORGANIZATIONS)
              .join(MEMBERS).on(MEMBERS.ORGANIZATION_ID.eq(ORGANIZATIONS.ID))
              .where(MEMBERS.USER_ID.eq(userId))
              .orderBy(ORGANIZATIONS.NAME, ORGANIZATIONS.CLOUD_ID)
              .fetch(Records.mapping(Organization::new));
  }

  /**
   * Gives up the claim of an app process on a deployment. Does nothing if the process does not hold the claim.
   *
   * @param organizationId The organization of the deployment.
   * @param owner          The name of the app process.
   */
  public void releaseDeploymentClaim(UUID organizationId, String owner) {
    dsl.update(DEPLOYMENTS)
       .setNull(DEPLOYMENTS.CLAIMED_BY)
       .setNull(DEPLOYMENTS.CLAIM_EXPIRES_AT)
       .where(DEPLOYMENTS.ORGANIZATION_ID.eq(organizationId))
       .and(DEPLOYMENTS.CLAIMED_BY.eq(owner))
       .execute();
  }

  /**
   * Moves the end of the claims that an app process holds.
   *
   * @param organizationIds The organizations of the deployments.
   * @param owner           The name of the app process.
   * @param expiresAt       When the claims now end.
   * @return The organizations whose claim the process still held, and so was renewed.
   */
  public Set<UUID> renewDeploymentClaims(Collection<UUID> organizationIds, String owner, Instant expiresAt) {
    return new HashSet<>(dsl.update(DEPLOYMENTS)
                            .set(DEPLOYMENTS.CLAIM_EXPIRES_AT, expiresAt)
                            .where(DEPLOYMENTS.ORGANIZATION_ID.in(organizationIds))
                            .and(DEPLOYMENTS.CLAIMED_BY.eq(owner))
                            .returning(DEPLOYMENTS.ORGANIZATION_ID)
                            .fetch()
                            .getValues(DEPLOYMENTS.ORGANIZATION_ID));
  }

  public void updateDeploymentState(UUID organizationId, DeploymentState state) {
    dsl.update(DEPLOYMENTS)
       .set(DEPLOYMENTS.STATE, state)
       .where(DEPLOYMENTS.ORGANIZATION_ID.eq(organizationId))
       .execute();
  }

  public void updateMemberRole(UUID organizationId, UUID userId, Role role) {
    dsl.update(MEMBERS)
       .set(MEMBERS.ROLE, role)
       .where(MEMBERS.ORGANIZATION_ID.eq(organizationId))
       .and(MEMBERS.USER_ID.eq(userId))
       .execute();
  }

  public void updateMemberState(UUID organizationId, UUID userId, MembershipState state, Instant joinedAt) {
    dsl.update(MEMBERS)
       .set(MEMBERS.STATE, state)
       .set(MEMBERS.JOINED_AT, joinedAt)
       .where(MEMBERS.ORGANIZATION_ID.eq(organizationId))
       .and(MEMBERS.USER_ID.eq(userId))
       .execute();
  }

  public void updateOrganizationName(UUID id, String name) {
    dsl.update(ORGANIZATIONS).set(ORGANIZATIONS.NAME, name).where(ORGANIZATIONS.ID.eq(id)).execute();
  }
}
