# GitHub setup for Week 1

The ZIP contains a source snapshot and a Git bundle. To restore the local branches, run these commands from the extracted directory that contains `week1-history.bundle`:

```bash
git init -b unpacking sis-working
git -C sis-working fetch ../week1-history.bundle "refs/heads/*:refs/heads/*"
git -C sis-working switch preview/week1
git -C sis-working branch --list
```

The six feature commits were prepared with Codex and carry its attribution. Configure your own name and verified GitHub email for your subsequent contributions.

## Repository and pull requests

1. Use a GitHub account registered with the official school email. Create the repository with an initial README on `main`, then create `develop` from `main` in the GitHub interface. Select repository visibility compatible with instructor access and Wiki availability. [Create a repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-new-repository) · [Manage branches](https://docs.github.com/en/pull-requests/how-tos/commit-changes/managing-branches-within-your-repository) · [Wiki availability](https://docs.github.com/en/communities/documenting-your-project-with-wikis)
2. Create the milestones and board from the [board plan](project-board.md), then open the [three issues](issues.md). Use the actual issue numbers in the PRs. [Create milestones](https://docs.github.com/en/issues/using-labels-and-milestones-to-track-work/creating-and-editing-milestones-for-issues-and-pull-requests) · [Create a project](https://docs.github.com/en/issues/planning-and-tracking-with-projects/creating-projects/creating-a-project)
3. Review the local code and check-in against your work. In the new GitHub repository initialized in step 1, transplant the feature commits onto the remote `develop`. Replace `OWNER` and the repo name with your actual repository coordinates. The planning rebase uses `-X theirs` so the project README takes precedence over the generated README. Review the resulting diffs before pushing.

```bash
cd sis-working
git remote add origin "https://github.com/OWNER/student-information-system.git"
git fetch origin
git rebase -X theirs --onto origin/develop develop feature/week1-planning
git rebase --onto origin/develop develop feature/week1-scaffolding
git diff origin/develop...feature/week1-planning
git diff origin/develop...feature/week1-scaffolding
git push -u origin feature/week1-planning feature/week1-scaffolding
```

4. Open the [two feature PRs](pull-requests.md) to `develop`. Review each diff, fill out its checklist and use the GitHub PR UI to merge accepted work. Keep `main` and `develop` updated through PRs. [Create a pull request](https://docs.github.com/en/pull-requests/how-tos/create-pull-requests/creating-a-pull-request)
5. Publish the verified [Week 1 progress note](check-in.md) to GitHub Wiki and update the board with the issue and PR links. [Add or edit Wiki pages](https://docs.github.com/en/communities/documenting-your-project-with-wikis/adding-or-editing-wiki-pages)

## Docker Hub

Create and verify the account using the official school email. The first image push is scheduled for Week 2. The course naming pattern is `<school-username>/sis-project-app:<tag>`. Publish the real image URL in the README once the repository exists. [Create a Docker account](https://docs.docker.com/accounts/individual/create-account/)
