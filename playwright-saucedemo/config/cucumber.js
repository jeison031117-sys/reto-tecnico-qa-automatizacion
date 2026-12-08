module.exports = {
  default: {
    paths: ['src/features/**/*.feature'],
    require: ['src/support/**/*.ts', 'src/step-definitions/**/*.ts'],
    requireModule: ['ts-node/register'],
    language: 'es',
    format: [
      'progress-bar',
      'summary',
      'html:test-results/reports/cucumber-report.html',
      'json:test-results/reports/cucumber-report.json',
    ],
    formatOptions: { snippetInterface: 'async-await' },
    parallel: Number(process.env.PARALLEL || 2),
    retry: Number(process.env.RETRY || 0),
  },
};
