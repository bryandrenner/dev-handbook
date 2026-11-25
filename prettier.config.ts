import type { Config } from 'prettier'

export default {
  overrides: [
    {
      files: '*.md',
      options: {
        proseWrap: 'never',
      },
    },
  ],
  semi: false,
  singleQuote: true,
} satisfies Config
