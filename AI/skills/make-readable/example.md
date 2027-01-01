# Readable code example

## Before

```js
function readPlans(session, log) {
    const plans = [];
    const tmp = join(process.env.COPILOT_PROJECT_DIR, "tmp");
    if (!existsSync(tmp)) {
        return plans;
    }
    for (const name of readdirSync(tmp)) {
        if (!/^fix-issue-\d+-plan\.md$/.test(name)) {
            continue;
        }
        try {
            const text = readFileSync(join(tmp, name), "utf8");
            const plan = Bun.YAML.parse(/^---\r?\n([\s\S]*?)\r?\n---/.exec(text)[1]);
            if (plan.session !== session) {
                continue;
            }
            const [, title, issue] = /^(.*) #(\d+)$/.exec(plan.issue);
            if (typeof plan.repo !== "string") {
                throw new Error("The plan has no repo.");
            }
            plans.push({ issue: Number(issue), repo: plan.repo, text, title });
        } catch (error) {
            log(`${name}: ${error.stack}`);
        }
    }
    return plans;
}
```

## After

```js
function readSessionPlans(sessionId, logError) {
    const plans = [];
    const planFolder = join(process.env.COPILOT_PROJECT_DIR, "tmp");

    if (!existsSync(planFolder)) {
        return plans;
    }

    for (const fileName of readdirSync(planFolder)) {
        if (!/^fix-issue-\d+-plan\.md$/.test(fileName)) {
            continue;
        }

        // Several workers share this folder, so a broken plan from one must not stop the others.
        try {
            // The plan's details are in the YAML header, between the two "---" lines.
            const planText = readFileSync(join(planFolder, fileName), "utf8");
            const [, header] = /^---\r?\n([\s\S]*?)\r?\n---/.exec(planText);
            const plan = Bun.YAML.parse(header);

            if (plan.session !== sessionId) {
                continue;
            }

            // The issue is written as "Title #41", so split it into the title and the number.
            const [, title, issueNumber] = /^(.*) #(\d+)$/.exec(plan.issue);
            if (typeof plan.repo !== "string") {
                throw new Error("The plan has no repo.");
            }
            plans.push({ issue: Number(issueNumber), repo: plan.repo, text: planText, title });
        } catch (error) {
            logError(`${fileName}: ${error.stack}`);
        }
    }

    return plans;
}
```

The folder, file name and session checks need no comment. The last three statements in `try` stay together because they
are one step: check the plan and keep it.

## One-line statements

These lines come from different places in one file.

Before:

```js
if (!line) continue;

if (!issues || typeof issues !== "object" || Array.isArray(issues)) throw new Error("Invalid issue list");

const hasTitle = typeof issue.title === "string" && issue.title.length > 0;
if (!hasTitle && (issue.open || issue.title !== null)) throw new Error("Invalid issue title");

if (issue.status === null) delete issues[number];
else issue.open = false;
```

After:

```js
if (!line) continue;

if (!issues || typeof issues !== "object" || Array.isArray(issues)) {
    throw new Error("Invalid issue list");
}

// Until an issue is loaded from GitHub, it has no title and is not open.
const hasTitle = typeof issue.title === "string" && issue.title.length > 0;
const isLoaded = issue.open || issue.title !== null;
if (!hasTitle && isLoaded) {
    throw new Error("Invalid issue title");
}

if (issue.status === null) {
    delete issues[number];
} else {
    issue.open = false;
}
```

The first line stays as it is, because it has one short condition and a plain `continue`. The title condition was hard
to work out, so its second part got a name.

## Too many segments

These lines are one step, so they belong together:

```js
const planText = readFileSync(planPath, "utf8");

const [, header] = planHeaderPattern.exec(planText);

const plan = Bun.YAML.parse(header);
```

## Longer comment

Only for complex code with several steps:

```js
// Saves one event in a single transaction, so an error never leaves it half saved:
// 1. Create the tables on first use.
// 2. Save each plan that changed. This comes before the message, so a session's first answer already has a plan.
// 3. Save the message, but only if the session has a plan.
function saveEvent(event, plans, databasePath) {
```
