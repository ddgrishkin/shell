import { baseConfig } from './base.js';

export const libraryConfig = [
  ...baseConfig,
  {
    rules: {
      'no-restricted-imports': [
        'error',
        {
          patterns: [
            {
              group: ['**/apps/**', '../../apps/**', '../../../apps/**'],
              message: 'Packages must not import applications.',
            },
            {
              group: ['@ddgrishkin/*/src/**', '@ddgrishkin/*/dist/**'],
              message: 'Import package public entrypoints only.',
            },
          ],
        },
      ],
    },
  },
];

export default libraryConfig;
